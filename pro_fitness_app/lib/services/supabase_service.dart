import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/content_filter.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  String? get _userId => _client.auth.currentUser?.id;

  // ==========================================
  // OWNER AUTHENTICATION
  // ==========================================
  Future<void> loginOwner(String email, String password) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  // ==========================================
  // MEMBER AUTHENTICATION & DASHBOARD
  // ==========================================

  // Check if current user is an owner or member
  Future<String> getUserRole() async {
    final user = _client.auth.currentUser;
    if (user == null) return 'none';

    // Check metadata first
    if (user.userMetadata != null && user.userMetadata!['role'] != null) {
      return user.userMetadata!['role'];
    }

    try {
      // Fallback: Check if member
      final memberCheck = await _client
          .from('members')
          .select('id')
          .eq('auth_id', user.id)
          .maybeSingle();
      if (memberCheck != null) {
        return 'member';
      }

      // Fallback: Check if staff
      final staffCheck = await _client
          .from('staff')
          .select('id')
          .eq('auth_id', user.id)
          .maybeSingle();
      if (staffCheck != null) {
        return 'staff';
      }
    } catch (e) {
      // Ignore
    }
    return 'owner';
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
    double? totalFee,
    double? paidAmount,
    double? dueAmount,
    DateTime? dueDate,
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
    final actualPaid = paidAmount ?? amount;
    final actualTotal = totalFee ?? amount;
    final actualDue = dueAmount ??
        (actualTotal > actualPaid ? (actualTotal - actualPaid) : 0.0);

    Map<String, dynamic> memberResponse;
    try {
      memberResponse = await _client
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
            'total_fee': actualTotal,
            'paid_amount': actualPaid,
            'due_amount': actualDue,
            'due_date': actualDue > 0 && dueDate != null
                ? dueDate.toIso8601String()
                : null,
          })
          .select()
          .single();
    } catch (_) {
      // Fallback if dues columns not added yet
      memberResponse = await _client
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
    }

    final memberId = memberResponse['id'];

    await _client.from('payments').insert({
      'member_id': memberId,
      'amount': actualPaid,
      'method': paymentMethod,
      'plan_type': planType,
      'payment_date': DateTime.now().toUtc().toIso8601String(),
      'user_id': _userId,
    });

    await logActivity(
      action: 'MEMBER_REGISTERED',
      targetType: 'member',
      targetId: memberId.toString(),
      targetName: name,
      details: {
        'member_code': memberCode,
        'plan': planType,
        'paid_amount': actualPaid,
        'due_amount': actualDue,
      },
    );

    return memberCode;
  }

  Future<String> registerStaff({
    required String name,
    required String phone,
    String category = 'Trainer',
  }) async {
    final staffCode = await _client.rpc('generate_unique_code') as String;
    final userId = _client.auth.currentUser!.id;

    // Map category to valid Postgres enum staff_role_enum ('admin', 'staff', 'coach')
    final isTrainer = category.toLowerCase().contains('trainer');
    final dbRole = isTrainer ? 'coach' : 'staff';

    // 1. Try inserting with both 'category' and valid 'role' enum
    try {
      await _client.from('staff').insert({
        'user_id': userId,
        'staff_code': staffCode,
        'name': name,
        'phone': phone,
        'category': category,
        'role': dbRole,
      });
      return staffCode;
    } catch (e) {
      // 2. Fallback: if 'category' column does not exist yet in DB, insert with role only
      try {
        await _client.from('staff').insert({
          'user_id': userId,
          'staff_code': staffCode,
          'name': name,
          'phone': phone,
          'role': dbRole,
        });
        return staffCode;
      } catch (_) {
        // 3. Safety fallback: ensure role is always non-null with valid enum value 'staff'
        await _client.from('staff').insert({
          'user_id': userId,
          'staff_code': staffCode,
          'name': name,
          'phone': phone,
          'role': 'staff',
        });
      }
    }

    await logActivity(
      action: 'STAFF_REGISTERED',
      targetType: 'staff',
      targetName: name,
      details: {'category': category, 'staff_code': staffCode},
    );

    return staffCode;
  }

  Future<void> deleteStaff(String staffId, {String? staffName}) async {
    await _client.from('staff').delete().eq('id', staffId);
    await logActivity(
      action: 'STAFF_DELETED',
      targetType: 'staff',
      targetId: staffId,
      targetName: staffName,
    );
  }

  Future<Map<String, dynamic>> checkInMember(String memberCode) async {
    final memberList = await _client
        .from('members')
        .select()
        .eq('member_code', memberCode);

    if (memberList.isEmpty) {
      throw Exception('Invalid QR Code: Member not found.');
    }
    final member = memberList.first;
    final memberId = member['id'];

    final expiryDate = DateTime.parse(member['expiry_date']);
    if (DateTime.now().isAfter(expiryDate.add(const Duration(days: 1)))) {
      throw Exception(
        'Membership expired on ${expiryDate.toLocal().toString().split(' ')[0]}',
      );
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

  Future<void> deleteMember(String memberId, {String? memberName}) async {
    await _client.from('members').delete().eq('id', memberId);
    await logActivity(
      action: 'MEMBER_DELETED',
      targetType: 'member',
      targetId: memberId,
      targetName: memberName,
    );
  }

  Future<List<Map<String, dynamic>>> getMembers() async {
    return await _client
        .from('members')
        .select()
        .order('created_at', ascending: false);
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    final now = DateTime.now();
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

    List<dynamic> allMembers;
    try {
      allMembers = await _client
          .from('members')
          .select('id, status, plan_type, due_amount');
    } catch (_) {
      allMembers = await _client
          .from('members')
          .select('id, status, plan_type');
    }

    int totalActive = 0;
    int totalExpired = 0;
    double totalPendingDues = 0.0;
    int pendingDuesCount = 0;
    Map<String, int> planDistribution = {
      'monthly': 0,
      'quarterly': 0,
      'half_yearly': 0,
      'yearly': 0,
    };

    for (var m in allMembers) {
      if (m['status'] == 'active') {
        totalActive++;
      } else if (m['status'] == 'expired') {
        totalExpired++;
      }

      final plan = m['plan_type'] as String?;
      if (plan != null && planDistribution.containsKey(plan)) {
        planDistribution[plan] = (planDistribution[plan] ?? 0) + 1;
      }

      if (m['due_amount'] != null) {
        final due = (m['due_amount'] as num).toDouble();
        if (due > 0) {
          totalPendingDues += due;
          pendingDuesCount++;
        }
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
      'total_pending_dues': totalPendingDues,
      'pending_dues_count': pendingDuesCount,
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
    String? memberName,
    double? totalFee,
    double? paidAmount,
    double? dueAmount,
    DateTime? dueDate,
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

    final actualPaid = paidAmount ?? amount;
    final actualTotal = totalFee ?? amount;
    final actualDue = dueAmount ??
        (actualTotal > actualPaid ? (actualTotal - actualPaid) : 0.0);

    try {
      await _client
          .from('members')
          .update({
            'plan_type': planType,
            'expiry_date': newExpiry.toIso8601String(),
            'status': 'active',
            'start_date': startDate.toIso8601String(),
            'total_fee': actualTotal,
            'paid_amount': actualPaid,
            'due_amount': actualDue,
            'due_date': actualDue > 0 && dueDate != null
                ? dueDate.toIso8601String()
                : null,
          })
          .eq('id', memberId);
    } catch (_) {
      // Fallback if dues columns not added yet
      await _client
          .from('members')
          .update({
            'plan_type': planType,
            'expiry_date': newExpiry.toIso8601String(),
            'status': 'active',
            'start_date': startDate.toIso8601String(),
          })
          .eq('id', memberId);
    }

    await _client.from('payments').insert({
      'member_id': memberId,
      'amount': actualPaid,
      'method': paymentMethod,
      'plan_type': planType,
      'payment_date': DateTime.now().toUtc().toIso8601String(),
      'user_id': _userId,
    });

    await logActivity(
      action: 'MEMBER_RENEWED',
      targetType: 'member',
      targetId: memberId,
      targetName: memberName,
      details: {
        'plan': planType,
        'paid_amount': actualPaid,
        'due_amount': actualDue,
      },
    );
  }

  Future<void> collectDue({
    required String memberId,
    required String memberName,
    required double amount,
    required String paymentMethod,
  }) async {
    final memberRes = await _client
        .from('members')
        .select('total_fee, paid_amount, due_amount')
        .eq('id', memberId)
        .single();

    final double currentPaid =
        ((memberRes['paid_amount'] ?? 0) as num).toDouble();
    final double currentDue =
        ((memberRes['due_amount'] ?? 0) as num).toDouble();

    final double newPaid = currentPaid + amount;
    final double newDue = (currentDue - amount).clamp(0.0, double.infinity);

    await _client.from('members').update({
      'paid_amount': newPaid,
      'due_amount': newDue,
      if (newDue <= 0) 'due_date': null,
    }).eq('id', memberId);

    await _client.from('payments').insert({
      'member_id': memberId,
      'amount': amount,
      'method': paymentMethod,
      'plan_type': 'due_clearance',
      'payment_date': DateTime.now().toUtc().toIso8601String(),
      'user_id': _userId,
    });

    await logActivity(
      action: 'DUE_COLLECTED',
      targetType: 'member',
      targetId: memberId,
      targetName: memberName,
      details: {
        'amount': amount,
        'method': paymentMethod,
        'remaining_due': newDue,
      },
    );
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

  // ==========================================
  // AUDIT TRAIL LOGGING
  // ==========================================

  Future<void> logActivity({
    required String action,
    required String targetType,
    String? targetId,
    String? targetName,
    Map<String, dynamic>? details,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return;
      final actorId = user.id;
      final actorName =
          user.userMetadata?['full_name'] ?? user.email ?? 'Super Admin';
      final actorRole = user.userMetadata?['role'] ?? 'owner';

      await _client.from('audit_logs').insert({
        'user_id': _userId,
        'actor_id': actorId,
        'actor_name': actorName,
        'actor_role': actorRole,
        'action': action,
        'target_type': targetType,
        'target_id': targetId,
        'target_name': targetName,
        'details': details,
      });
    } catch (_) {
      // Defensive fallback if audit_logs table not created yet
    }
  }

  Future<List<Map<String, dynamic>>> getAuditLogs({int limit = 100}) async {
    try {
      final res = await _client
          .from('audit_logs')
          .select()
          .order('created_at', ascending: false)
          .limit(limit);
      return List<Map<String, dynamic>>.from(res);
    } catch (_) {
      return [];
    }
  }

  // ==========================================
  // GYM NOTICE BOARD / ANNOUNCEMENTS
  // ==========================================

  Future<List<Map<String, dynamic>>> getAnnouncements({
    bool activeOnly = false,
  }) async {
    try {
      var query = _client.from('announcements').select();
      if (activeOnly) {
        query = query.eq('is_active', true);
      }
      final res = await query.order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(res);
    } catch (_) {
      return [];
    }
  }

  Future<void> createAnnouncement({
    required String title,
    required String message,
    String category = 'General',
    String priority = 'normal',
    DateTime? expiresAt,
  }) async {
    final user = _client.auth.currentUser;
    final createdByName =
        user?.userMetadata?['full_name'] ?? user?.email ?? 'Super Admin';

    await _client.from('announcements').insert({
      'user_id': _userId,
      'title': title,
      'message': message,
      'category': category,
      'priority': priority,
      'created_by_name': createdByName,
      'is_active': true,
      if (expiresAt != null) 'expires_at': expiresAt.toUtc().toIso8601String(),
    });

    await logActivity(
      action: 'ANNOUNCEMENT_POSTED',
      targetType: 'announcement',
      targetName: title,
      details: {
        'category': category,
        'priority': priority,
      },
    );
  }

  Future<void> toggleAnnouncement(
    String id,
    bool isActive, {
    String? title,
  }) async {
    await _client
        .from('announcements')
        .update({'is_active': isActive})
        .eq('id', id);

    await logActivity(
      action: isActive ? 'ANNOUNCEMENT_ACTIVATED' : 'ANNOUNCEMENT_DEACTIVATED',
      targetType: 'announcement',
      targetId: id,
      targetName: title,
    );
  }

  Future<void> deleteAnnouncement(String id, {String? title}) async {
    await _client.from('announcements').delete().eq('id', id);

    await logActivity(
      action: 'ANNOUNCEMENT_DELETED',
      targetType: 'announcement',
      targetId: id,
      targetName: title,
    );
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
