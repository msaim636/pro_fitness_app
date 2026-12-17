import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/content_filter.dart';
import '../core/membership_expiry.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  String? get _userId => _client.auth.currentUser?.id;

  bool _isMissingAdminAccountsTable(Object error) {
    final message = error.toString().toLowerCase();
    return message.contains('pgrst205') ||
        message.contains('could not find the table') ||
        message.contains('schema cache') ||
        (message.contains('admin_accounts') &&
            message.contains('does not exist'));
  }

  // ==========================================
  // OWNER AUTHENTICATION
  // ==========================================
  Future<void> loginOwner(String email, String password) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  // ==========================================
  // MEMBER AUTHENTICATION & DASHBOARD
  // ==========================================

  // Resolve access from database records; user-editable metadata is not trusted.
  Future<String> getUserRole() async {
    final user = _client.auth.currentUser;
    if (user == null) return 'none';

    final member = await _client
        .from('members')
        .select('id')
        .eq('auth_id', user.id)
        .maybeSingle();
    if (member != null) return 'member';

    final staff = await _client
        .from('staff')
        .select('id')
        .eq('auth_id', user.id)
        .maybeSingle();
    if (staff != null) return 'staff';

    try {
      final admin = await _client
          .from('admin_accounts')
          .select('user_id')
          .eq('user_id', user.id)
          .maybeSingle();
      return admin == null ? 'none' : 'admin';
    } catch (error) {
      if (_isMissingAdminAccountsTable(error)) {
        throw Exception(
          'Admin access setup is incomplete. Apply '
          'database_scripts/secure_admin_accounts_and_tenant_rls.sql '
          'and add this Auth user to public.admin_accounts.',
        );
      }
      rethrow;
    }
  }

  Future<String> _getGymId() async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Not authenticated.');

    final staff = await _client
        .from('staff')
        .select('user_id')
        .eq('auth_id', user.id)
        .maybeSingle();
    if (staff != null) return staff['user_id'] as String;

    final admin = await _client
        .from('admin_accounts')
        .select('user_id')
        .eq('user_id', user.id)
        .maybeSingle();
    if (admin == null) throw Exception('Admin access is not configured.');
    return user.id;
  }

  // Member signs up / claims account
  Future<void> claimMemberAccount(String memberCode, String password) async {
    final email = "$memberCode@profitness.com";

    // 1. Sign up as a new auth user
    try {
      final res = await _client.auth.signUp(email: email, password: password);

      if (res.user == null) {
        throw Exception('Failed to create account.');
      }
    } on AuthException catch (e) {
      if (e.message.toLowerCase().contains('already registered') ||
          e.code == 'user_already_exists') {
        throw Exception(
          'This account is already set up. Please go back and use the LOGIN button.',
        );
      }
      rethrow;
    }

    // 2. Call unified RPC to link account and get role
    try {
      final role = await _client.rpc(
        'claim_user_account',
        params: {'p_code': memberCode},
      ) as String;
      // Update metadata with actual role
      await _client.auth.updateUser(UserAttributes(data: {'role': role}));
    } catch (e) {
      throw Exception(
        'Could not link account. Make sure the registration number is correct and not already claimed. ($e)',
      );
    }
  }

  // Member login
  Future<void> loginMember(String memberCode, String password) async {
    final email = "$memberCode@profitness.com";

    // Attempt login with generic email
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
    } catch (e) {
      // Fallback for old users who used @member.profitness.com
      if (e is AuthException &&
          e.message.toLowerCase().contains('invalid login credentials')) {
        try {
          final oldEmail = "$memberCode@member.profitness.com";
          await _client.auth.signInWithPassword(
            email: oldEmail,
            password: password,
          );
        } catch (e2) {
          throw Exception('Invalid Registration Number or Password.');
        }
      } else {
        throw Exception('Invalid Registration Number or Password.');
      }
    }

    // Expiry check logic (only for members)
    try {
      final res = await _client.auth.getUser();
      if (res.user != null) {
        final role = res.user!.userMetadata?['role'];
        if (role == 'member') {
          final memberCheck = await _client
              .from('members')
              .select('expiry_date')
              .eq('auth_id', res.user!.id)
              .maybeSingle();
          if (memberCheck == null) {
            await _client.auth.signOut();
            throw Exception(
              'Your account has been removed. Please contact the gym owner.',
            );
          }
          final expiryStr = memberCheck['expiry_date'];
          if (expiryStr != null) {
            final expiry = DateTime.tryParse(expiryStr.toString());
            if (expiry != null) {
              final today = DateTime.now();
              final expiryDate = DateTime(
                expiry.year,
                expiry.month,
                expiry.day,
              );
              if (expiryDate.isBefore(
                DateTime(today.year, today.month, today.day),
              )) {
                await _client.auth.signOut();
                throw Exception('Please renew your membership and then login.');
              }
            }
          }
        }
      }
    } catch (e) {
      if (e.toString().contains('renew') || e.toString().contains('removed')) {
        rethrow;
      }
    }
  }

  // Get logged-in member's profile
  Future<Map<String, dynamic>> getMemberProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Not logged in');

    final data = await _client
        .from('members')
        .select()
        .eq('auth_id', user.id)
        .single();
    return data;
  }

  // ==========================================
  // OWNER DASHBOARD METHODS
  // ==========================================

  Future<String> registerMember({
    required String name,
    required String phone,
    required String gender,
    required String planType,
    required double amount,
    required String paymentMethod,
  }) async {
    DateTime startDate = DateTime.now();
    DateTime expiryDate;

    switch (planType) {
      case 'monthly':
        expiryDate = DateTime(
          startDate.year,
          startDate.month + 1,
          startDate.day,
        );
        break;
      case 'quarterly':
        expiryDate = DateTime(
          startDate.year,
          startDate.month + 3,
          startDate.day,
        );
        break;
      case 'half_yearly':
        expiryDate = DateTime(
          startDate.year,
          startDate.month + 6,
          startDate.day,
        );
        break;
      case 'yearly':
        expiryDate = DateTime(
          startDate.year + 1,
          startDate.month,
          startDate.day,
        );
        break;
      default:
        expiryDate = DateTime(
          startDate.year,
          startDate.month + 1,
          startDate.day,
        );
    }

    final memberCode = await _client.rpc('generate_unique_code') as String;

    final memberResponse = await _client
        .from('members')
        .insert({
          'member_code': memberCode,
          'name': name,
          'phone': phone.isEmpty ? null : phone,
          'gender': gender,
          'plan_type': planType,
          'start_date': startDate.toIso8601String(),
          'expiry_date': expiryDate.toIso8601String(),
          'status': 'active',
          'user_id': _userId,
        })
        .select()
        .single();

    final memberId = memberResponse['id'];

    await _client.from('payments').insert({
      'member_id': memberId,
      'amount': amount,
      'method': paymentMethod,
      'plan_type': planType,
      'payment_date': DateTime.now().toUtc().toIso8601String(),
      'user_id': _userId,
    });

    return memberCode;
  }

  Future<String> registerStaff({
    required String name,
    required String phone,
  }) async {
    final staffCode = await _client.rpc('generate_unique_code') as String;

    await _client.from('staff').insert({
      'user_id': _client.auth.currentUser!.id,
      'staff_code': staffCode,
      'name': name,
      'phone': phone,
      'role': 'staff',
    });

    return staffCode;
  }

  Future<Map<String, dynamic>> checkInMember(String memberCode) async {
    final gymId = await _getGymId();
    final memberList = await _client
        .from('members')
        .select()
        .eq('member_code', memberCode)
        .eq('user_id', gymId);

    if (memberList.isEmpty) {
      throw Exception('Invalid QR Code: Member not found.');
    }
    final member = memberList.first;
    final memberId = member['id'];

    if (isMembershipExpired(member['expiry_date'])) {
      return {
        ...Map<String, dynamic>.from(member),
        'is_expired': true,
        'already_checked_in': false,
      };
    }

    final now = DateTime.now();
    final todayStr =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    final today = DateTime(now.year, now.month, now.day);

    final startOfDay = today.toUtc().toIso8601String();

    final attendanceLogs = await _client
        .from('attendance')
        .select()
        .eq('member_id', memberId)
        .gte('check_in_time', startOfDay);

    if (attendanceLogs.isNotEmpty) {
      throw Exception('Member already checked in today!');
    }

    await _client.from('attendance').insert({
      'member_id': memberId,
      'slot_type': member['gender'] == 'female' ? 'ladies' : 'general',
      'user_id': member['user_id'],
    });

    // --- Streak Update Logic ---
    int currentStreak = member['current_streak'] ?? 0;
    int longestStreak = member['longest_streak'] ?? 0;
    String? lastCheckInDateStr = member['last_check_in_date'];

    if (lastCheckInDateStr != null) {
      final lastCheckIn = DateTime.parse(lastCheckInDateStr);
      final difference = today.difference(lastCheckIn).inDays;

      if (difference == 1) {
        currentStreak += 1;
      } else if (difference > 1) {
        currentStreak = 1;
      }
    } else {
      currentStreak = 1;
    }

    if (currentStreak > longestStreak) {
      longestStreak = currentStreak;
    }

    // Persist new streak data
    await _client
        .from('members')
        .update({
          'current_streak': currentStreak,
          'longest_streak': longestStreak,
          'last_check_in_date': todayStr,
        })
        .eq('id', memberId);

    final updatedMember = Map<String, dynamic>.from(member);
    updatedMember['current_streak'] = currentStreak;
    updatedMember['longest_streak'] = longestStreak;
    updatedMember['last_check_in_date'] = todayStr;

    return updatedMember;
  }

  Future<void> deleteMember(String memberId) async {
    await _client.from('members').delete().eq('id', memberId);
  }

  Future<List<Map<String, dynamic>>> getMembers() async {
    final gymId = await _getGymId();
    final members = await _client
        .from('members')
        .select()
        .eq('user_id', gymId)
        .order('created_at', ascending: false);
    return members.map((member) {
      final result = Map<String, dynamic>.from(member);
      result['is_expired'] =
          isMembershipExpired(result['expiry_date']) ||
          result['status'] == 'expired';
      return result;
    }).toList();
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    final now = membershipToday;
    final startOfDay = DateTime(
      now.year,
      now.month,
      now.day,
    ).toUtc().toIso8601String();
    final startOfMonth = DateTime(
      now.year,
      now.month,
      1,
    ).toUtc().toIso8601String();

    final allMembers = await _client
        .from('members')
        .select('id, status, plan_type, expiry_date');
    int totalActive = 0;
    int totalExpired = 0;
    Map<String, int> planDistribution = {
      'monthly': 0,
      'quarterly': 0,
      'half_yearly': 0,
      'yearly': 0,
    };

    for (var m in allMembers) {
      final expired =
          isMembershipExpired(m['expiry_date']) || m['status'] == 'expired';
      if (expired) {
        totalExpired++;
      } else if (m['status'] == 'active') {
        totalActive++;
      }

      final plan = m['plan_type'] as String?;
      if (plan != null && planDistribution.containsKey(plan)) {
        planDistribution[plan] = (planDistribution[plan] ?? 0) + 1;
      }
    }

    final checkInsList = await _client
        .from('attendance')
        .select('id')
        .gte('check_in_time', startOfDay);
    final checkInsToday = checkInsList.length;

    final paymentsRes = await _client
        .from('payments')
        .select('amount, payment_date')
        .gte('payment_date', startOfMonth);
    double totalRevenue = 0;
    List<double> weeklyRevenue = [0.0, 0.0, 0.0, 0.0];

    for (var payment in paymentsRes) {
      final amount = (payment['amount'] ?? 0) as num;
      totalRevenue += amount;
      if (payment['payment_date'] != null) {
        final date = DateTime.parse(payment['payment_date']).toLocal();
        if (date.day <= 7) {
          weeklyRevenue[0] += amount.toDouble();
        } else if (date.day <= 14) {
          weeklyRevenue[1] += amount.toDouble();
        } else if (date.day <= 21) {
          weeklyRevenue[2] += amount.toDouble();
        } else {
          weeklyRevenue[3] += amount.toDouble();
        }
      }
    }

    int maxCapacity = totalActive == 0 ? 150 : totalActive;
    double targetRevenue = 20000.0;

    double renewalsPercent = 0.0;
    if (allMembers.isNotEmpty) {
      renewalsPercent = (totalActive / allMembers.length) * 100;
    }

    return {
      'total_members': allMembers.length,
      'total_active': totalActive,
      'total_expired': totalExpired,
      'check_ins_today': checkInsToday,
      'revenue': totalRevenue,
      'weekly_revenue': weeklyRevenue,
      'max_capacity': maxCapacity,
      'target_revenue': targetRevenue,
      'renewals_percent': renewalsPercent,
      'plan_distribution': planDistribution,
    };
  }

  Future<void> renewMember({
    required String memberId,
    required String currentExpiryIso,
    required String planType,
    required double amount,
    required String paymentMethod,
  }) async {
    DateTime now = DateTime.now();
    DateTime currentExpiry = DateTime.parse(currentExpiryIso);
    DateTime startDate = currentExpiry.isBefore(now) ? now : currentExpiry;
    DateTime newExpiry;

    switch (planType) {
      case 'monthly':
        newExpiry = DateTime(
          startDate.year,
          startDate.month + 1,
          startDate.day,
        );
        break;
      case 'quarterly':
        newExpiry = DateTime(
          startDate.year,
          startDate.month + 3,
          startDate.day,
        );
        break;
      case 'half_yearly':
        newExpiry = DateTime(
          startDate.year,
          startDate.month + 6,
          startDate.day,
        );
        break;
      case 'yearly':
        newExpiry = DateTime(
          startDate.year + 1,
          startDate.month,
          startDate.day,
        );
        break;
      default:
        newExpiry = DateTime(
          startDate.year,
          startDate.month + 1,
          startDate.day,
        );
    }

    await _client
        .from('members')
        .update({
          'plan_type': planType,
          'expiry_date': newExpiry.toIso8601String(),
          'status': 'active',
          'start_date': startDate.toIso8601String(),
        })
        .eq('id', memberId);

    await _client.from('payments').insert({
      'member_id': memberId,
      'amount': amount,
      'method': paymentMethod,
      'plan_type': planType,
      'payment_date': DateTime.now().toUtc().toIso8601String(),
      'user_id': _userId,
    });
  }

  Future<List<int>> getWeeklyCheckins() async {
    final now = DateTime.now();
    final List<int> dailyCounts = List.filled(7, 0);
    final sevenDaysAgo = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(days: 6)).toUtc().toIso8601String();

    final attendance = await _client
        .from('attendance')
        .select('check_in_time')
        .gte('check_in_time', sevenDaysAgo);

    for (var record in attendance) {
      final dateStr = record['check_in_time'] as String;
      final date = DateTime.parse(dateStr).toLocal();
      final difference = DateTime(
        now.year,
        now.month,
        now.day,
      ).difference(DateTime(date.year, date.month, date.day)).inDays;
      if (difference >= 0 && difference < 7) {
        dailyCounts[6 - difference]++;
      }
    }
    return dailyCounts;
  }

  // ==========================================
  // SLOTS & BOOKINGS (Owner & Member logic)
  // ==========================================

  Future<List<Map<String, dynamic>>> getSlots(DateTime date) async {
    final dateStr =
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    // We don't filter by eq('user_id', _userId!) here because RLS handles it.
    // RLS: Owner sees own, Member sees gym's slots.
    final slotsRes = await _client.from('slots').select().order('start_time');
    final bookingsRes = await _client
        .from('slot_bookings')
        .select('slot_id')
        .eq('booking_date', dateStr);

    final counts = <String, int>{};
    for (var b in bookingsRes) {
      final sId = b['slot_id'] as String;
      counts[sId] = (counts[sId] ?? 0) + 1;
    }

    final result = <Map<String, dynamic>>[];
    for (var slot in slotsRes) {
      final slotId = slot['id'] as String;
      final copy = Map<String, dynamic>.from(slot);
      copy['booked_count'] = counts[slotId] ?? 0;
      result.add(copy);
    }
    return result;
  }

  Future<List<Map<String, dynamic>>> getSlotBookingsDetails(
    String slotId,
    DateTime date,
  ) async {
    final dateStr =
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    final res = await _client
        .from('slot_bookings')
        .select('id, members (id, name, phone, member_code, plan_type)')
        .eq('slot_id', slotId)
        .eq('booking_date', dateStr);

    return List<Map<String, dynamic>>.from(res);
  }

  Future<void> createSlot(Map<String, dynamic> slotData) async {
    slotData['user_id'] = _userId;
    await _client.from('slots').insert(slotData);
  }

  Future<void> updateSlot(String slotId, Map<String, dynamic> slotData) async {
    await _client.from('slots').update(slotData).eq('id', slotId);
  }

  Future<void> deleteSlot(String slotId) async {
    await _client.from('slots').delete().eq('id', slotId);
  }

  Future<void> addBooking(String slotId, String memberId, DateTime date) async {
    final dateStr =
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    try {
      await _client.rpc(
        'book_slot',
        params: {
          'p_slot_id': slotId,
          'p_member_id': memberId,
          'p_booking_date': dateStr,
        },
      );
    } catch (e) {
      final errorMsg = e.toString().toLowerCase();
      if (errorMsg.contains('already booked')) {
        throw Exception('Member already booked in this slot');
      } else if (errorMsg.contains('slot full')) {
        throw Exception('Slot is full');
      } else {
        throw Exception('Booking failed: $e');
      }
    }
  }

  Future<void> removeBooking(String bookingId) async {
    await _client.from('slot_bookings').delete().eq('id', bookingId);
  }

  // ==========================================
  // MUSIC REQUESTS
  // ==========================================

  Future<void> suggestSong(
    String songTitle,
    String? artist,
    String gymId,
  ) async {
    final title = songTitle.trim();
    if (title.isEmpty) throw Exception('Song title is required.');

    if (ContentFilter.containsBlockedWord(title) ||
        (artist != null && ContentFilter.containsBlockedWord(artist))) {
      throw Exception('Request contains inappropriate content.');
    }

    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Not authenticated.');

    final memberRes = await _client
        .from('members')
        .select('id, user_id')
        .eq('auth_id', user.id)
        .limit(1);
    if (memberRes.isEmpty) throw Exception('Member profile not found.');
    final memberId = memberRes.first['id'];

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startOfDay = today.toUtc().toIso8601String();

    // Check if user has already suggested 2 songs today
    final mySuggestions = await _client
        .from('music_requests')
        .select('id')
        .eq('member_id', memberId)
        .gte('created_at', startOfDay);

    if (mySuggestions.length >= 2) {
      throw Exception('You can only suggest up to 2 songs per day.');
    }

    // Check for duplicate title today in the same gym (case-insensitive)
    final existingRequests = await _client
        .from('music_requests')
        .select('id, song_title')
        .eq('user_id', gymId)
        .gte('created_at', startOfDay);

    String? duplicateId;
    for (final req in existingRequests) {
      if (req['song_title'].toString().toLowerCase() == title.toLowerCase()) {
        duplicateId = req['id'];
        break;
      }
    }

    if (duplicateId != null) {
      // It exists, auto-vote instead of duplicating
      try {
        await voteSong(duplicateId, memberId: memberId);
      } catch (e) {
        // Might already be voted by them, that's fine
      }
      return;
    }

    // Insert new request
    await _client.from('music_requests').insert({
      'user_id': gymId,
      'member_id': memberId,
      'song_title': title,
      'artist': artist?.trim(),
      'status': 'pending',
      'vote_count': 0,
    });
  }

  Future<List<Map<String, dynamic>>> getTodaysSuggestions(String gymId) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startOfDay = today.toUtc().toIso8601String();

    final requests = await _client
        .from('music_requests')
        .select()
        .eq('user_id', gymId)
        .inFilter('status', ['pending', 'approved', 'played'])
        .gte('created_at', startOfDay)
        .order('vote_count', ascending: false);

    // We also need to know if the current user voted on each.
    final user = _client.auth.currentUser;
    if (user == null) return requests;

    final memberRes = await _client
        .from('members')
        .select('id')
        .eq('auth_id', user.id)
        .limit(1);
    if (memberRes.isEmpty) return requests;
    final memberId = memberRes.first['id'];

    final myVotes = await _client
        .from('music_votes')
        .select('request_id')
        .eq('member_id', memberId)
        .gte('created_at', startOfDay);

    final votedRequestIds = myVotes.map((v) => v['request_id']).toSet();

    return requests.map((req) {
      final map = Map<String, dynamic>.from(req);
      map['has_voted'] = votedRequestIds.contains(req['id']);
      return map;
    }).toList();
  }

  Future<void> voteSong(String requestId, {String? memberId}) async {
    if (memberId == null) {
      final user = _client.auth.currentUser;
      if (user == null) throw Exception('Not authenticated.');
      final memberRes = await _client
          .from('members')
          .select('id')
          .eq('auth_id', user.id)
          .limit(1);
      if (memberRes.isEmpty) throw Exception('Member profile not found.');
      memberId = memberRes.first['id'] as String;
    }
    await _client.rpc(
      'vote_song',
      params: {'p_request_id': requestId, 'p_member_id': memberId},
    );
  }

  Future<void> unvoteSong(String requestId) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Not authenticated.');
    final memberRes = await _client
        .from('members')
        .select('id')
        .eq('auth_id', user.id)
        .limit(1);
    if (memberRes.isEmpty) throw Exception('Member profile not found.');
    final memberId = memberRes.first['id'];

    await _client.rpc(
      'unvote_song',
      params: {'p_request_id': requestId, 'p_member_id': memberId},
    );
  }

  Future<List<Map<String, dynamic>>> getMusicQueueForStaff() async {
    if (_userId == null) throw Exception('Not authenticated as staff/owner.');

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startOfDay = today.toUtc().toIso8601String();

    return await _client
        .from('music_requests')
        .select('*, members(name, member_code)')
        .eq('user_id', _userId!)
        .gte('created_at', startOfDay)
        .order('status', ascending: true) // To show pending/approved first
        .order('vote_count', ascending: false);
  }

  Future<void> updateRequestStatus(String requestId, String status) async {
    if (_userId == null) throw Exception('Not authenticated.');
    final data = <String, dynamic>{'status': status};
    if (status == 'played') {
      data['played_at'] = DateTime.now().toUtc().toIso8601String();
    }
    await _client.from('music_requests').update(data).eq('id', requestId);
  }

  Future<Map<String, dynamic>?> getNowPlaying(String gymId) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startOfDay = today.toUtc().toIso8601String();

    final res = await _client
        .from('music_requests')
        .select()
        .eq('user_id', gymId)
        .eq('status', 'played')
        .gte('created_at', startOfDay)
        .order('played_at', ascending: false)
        .limit(1);

    return res.isNotEmpty ? res.first : null;
  }
}

final supabaseService = SupabaseService();

String? badgeForStreak(int streak) {
  if (streak >= 60) return 'Legend 👑';
  if (streak >= 30) return 'Unstoppable ⚡';
  if (streak >= 15) return 'Iron Habit 🏆';
  if (streak >= 7) return 'Consistency Builder 💪';
  if (streak >= 3) return 'Getting Started 🔥';
  return null;
}
