import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final _client = Supabase.instance.client;

  String? get _userId => _client.auth.currentUser?.id;

  // Generate unique member code
  String _generateMemberCode() {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    return 'PFS-$timestamp';
  }

  // Register a new member
  Future<Map<String, dynamic>> registerMember({
    required String name,
    required String phone,
    required String gender,
    String? cnic,
    required String planType,
    required double amount,
    required String paymentMethod,
  }) async {
    final memberCode = _generateMemberCode();
    
    DateTime now = DateTime.now();
    DateTime expiryDate;
    switch (planType) {
      case 'monthly':
        expiryDate = DateTime(now.year, now.month + 1, now.day);
        break;
      case 'quarterly':
        expiryDate = DateTime(now.year, now.month + 3, now.day);
        break;
      case 'half_yearly':
        expiryDate = DateTime(now.year, now.month + 6, now.day);
        break;
      case 'yearly':
        expiryDate = DateTime(now.year + 1, now.month, now.day);
        break;
      default:
        expiryDate = DateTime(now.year, now.month + 1, now.day);
    }

    // Insert into members
    final memberResponse = await _client.from('members').insert({
      'member_code': memberCode,
      'name': name,
      'phone': phone.isEmpty ? 'NONE_${DateTime.now().millisecondsSinceEpoch}' : phone,
      'gender': gender,
      'cnic': cnic,
      'plan_type': planType,
      'start_date': now.toIso8601String(),
      'expiry_date': expiryDate.toIso8601String(),
      'status': 'active',
      'user_id': _userId,
    }).select().single();

    final memberId = memberResponse['id'];

    // Insert into payments
    await _client.from('payments').insert({
      'member_id': memberId,
      'amount': amount,
      'method': paymentMethod,
      'plan_type': planType,
      'payment_date': now.toUtc().toIso8601String(),
      'user_id': _userId,
    });

    return {
      'member_code': memberCode,
      'expiry_date': expiryDate,
      'member_id': memberId,
    };
  }

  // Check-in a member by QR / Code
  Future<Map<String, dynamic>?> checkInMember(String memberCode) async {
    final memberList = await _client.from('members').select().eq('member_code', memberCode).eq('user_id', _userId!);
    
    if (memberList.isEmpty) return null; // Member not found
    
    final member = Map<String, dynamic>.from(memberList.first);
    final memberId = member['id'];
    
    // Check if expired
    final expiry = DateTime.parse(member['expiry_date']);
    if (expiry.isBefore(DateTime.now())) {
      member['is_expired'] = true;
      // update status to expired if not already
      if (member['status'] != 'expired') {
        await _client.from('members').update({'status': 'expired'}).eq('id', memberId).eq('user_id', _userId!);
      }
    } else {
      member['is_expired'] = false;
    }

    // Check if already checked in today
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day).toUtc().toIso8601String();
    
    final todaysCheckIns = await _client
        .from('attendance')
        .select()
        .eq('member_id', memberId)
        .gte('check_in_time', startOfDay)
        .eq('user_id', _userId!);
        
    if (todaysCheckIns.isNotEmpty) {
      member['already_checked_in'] = true;
      member['check_in_time'] = todaysCheckIns.first['check_in_time'];
    } else {
      member['already_checked_in'] = false;
      // Log check-in
      await _client.from('attendance').insert({
        'member_id': memberId,
        'user_id': _userId,
        'slot_type': 'general',
      });
      member['check_in_time'] = DateTime.now().toUtc().toIso8601String();
    }
    
    // Get total checkins
    final allAttendance = await _client
        .from('attendance')
        .select()
        .eq('member_id', memberId)
        .gte('check_in_time', member['start_date'])
        .eq('user_id', _userId!);
    
    member['check_in_count'] = allAttendance.length;
    
    return member;
  }

  // Delete a member
  Future<void> deleteMember(String memberId) async {
    await _client.from('members').delete().eq('id', memberId).eq('user_id', _userId!);
  }

  Future<List<Map<String, dynamic>>> getMembers() async {
    return await _client.from('members').select().eq('user_id', _userId!).order('created_at', ascending: false);
  }

  // Get Dashboard Stats
  Future<Map<String, dynamic>> getDashboardStats() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day).toUtc().toIso8601String();
    final startOfMonth = DateTime(now.year, now.month, 1).toUtc().toIso8601String();

    final allMembers = await _client.from('members').select('id, status, plan_type').eq('user_id', _userId!);
    int totalActive = 0;
    int totalExpired = 0;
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
    }

    // Check-ins Today
    final checkInsList = await _client.from('attendance').select('id').gte('check_in_time', startOfDay).eq('user_id', _userId!);
    final checkInsToday = checkInsList.length;

    // Revenue this month (bucketed by week)
    final paymentsRes = await _client.from('payments').select('amount, payment_date').gte('payment_date', startOfMonth).eq('user_id', _userId!);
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

  // Renew a member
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
        newExpiry = DateTime(startDate.year, startDate.month + 1, startDate.day);
        break;
      case 'quarterly':
        newExpiry = DateTime(startDate.year, startDate.month + 3, startDate.day);
        break;
      case 'half_yearly':
        newExpiry = DateTime(startDate.year, startDate.month + 6, startDate.day);
        break;
      case 'yearly':
        newExpiry = DateTime(startDate.year + 1, startDate.month, startDate.day);
        break;
      default:
        newExpiry = DateTime(startDate.year, startDate.month + 1, startDate.day);
    }

    await _client.from('members').update({
      'plan_type': planType,
      'expiry_date': newExpiry.toIso8601String(),
      'status': 'active',
      'start_date': startDate.toIso8601String(),
    }).eq('id', memberId).eq('user_id', _userId!);

    await _client.from('payments').insert({
      'member_id': memberId,
      'amount': amount,
      'method': paymentMethod,
      'plan_type': planType,
      'payment_date': DateTime.now().toUtc().toIso8601String(),
      'user_id': _userId,
    });
  }

  // Fetch weekly check-ins for the graph
  Future<List<int>> getWeeklyCheckins() async {
    final now = DateTime.now();
    final List<int> dailyCounts = List.filled(7, 0);
    
    final sevenDaysAgo = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6)).toUtc().toIso8601String();
    
    final attendance = await _client.from('attendance')
        .select('check_in_time')
        .gte('check_in_time', sevenDaysAgo)
        .eq('user_id', _userId!);
        
    for (var record in attendance) {
      final dateStr = record['check_in_time'] as String;
      final date = DateTime.parse(dateStr).toLocal();
      final difference = DateTime(now.year, now.month, now.day).difference(DateTime(date.year, date.month, date.day)).inDays;
      if (difference >= 0 && difference < 7) {
        dailyCounts[6 - difference]++;
      }
    }
    return dailyCounts;
  }
  
  // --- Slots & Bookings ---
  Future<List<Map<String, dynamic>>> getSlots(DateTime date) async {
    final dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    final slotsRes = await _client.from('slots').select().eq('user_id', _userId!).order('start_time');
    final bookingsRes = await _client.from('slot_bookings').select('slot_id').eq('booking_date', dateStr).eq('user_id', _userId!);
    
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

  Future<List<Map<String, dynamic>>> getSlotBookingsDetails(String slotId, DateTime date) async {
    final dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    final res = await _client
        .from('slot_bookings')
        .select('id, members (id, name, phone, member_code, plan_type)')
        .eq('slot_id', slotId)
        .eq('booking_date', dateStr)
        .eq('user_id', _userId!);
        
    return List<Map<String, dynamic>>.from(res);
  }

  Future<void> createSlot(Map<String, dynamic> slotData) async {
    slotData['user_id'] = _userId;
    await _client.from('slots').insert(slotData);
  }

  Future<void> updateSlot(String slotId, Map<String, dynamic> slotData) async {
    await _client.from('slots').update(slotData).eq('id', slotId).eq('user_id', _userId!);
  }

  Future<void> deleteSlot(String slotId) async {
    await _client.from('slots').delete().eq('id', slotId).eq('user_id', _userId!);
  }

  Future<void> addBooking(String slotId, String memberId, DateTime date) async {
    final dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    
    final existing = await _client.from('slot_bookings').select().eq('slot_id', slotId).eq('member_id', memberId).eq('booking_date', dateStr).eq('user_id', _userId!);
    if (existing.isNotEmpty) throw Exception('Member already booked in this slot');

    final slotData = await _client.from('slots').select('capacity').eq('id', slotId).single();
    final capacity = slotData['capacity'] ?? 20;

    final bookings = await _client.from('slot_bookings').select('id').eq('slot_id', slotId).eq('booking_date', dateStr).eq('user_id', _userId!);
    if (bookings.length >= capacity) throw Exception('Slot is full');

    await _client.from('slot_bookings').insert({
      'slot_id': slotId,
      'member_id': memberId,
      'booking_date': dateStr,
      'user_id': _userId,
    });
  }

  Future<void> removeBooking(String bookingId) async {
    await _client.from('slot_bookings').delete().eq('id', bookingId).eq('user_id', _userId!);
  }

  // ==========================================
  // MEMBER AUTHENTICATION & DASHBOARD METHODS
  // ==========================================

  // Check if current user is an owner or member
  Future<String> getUserRole() async {
    final user = _client.auth.currentUser;
    if (user == null) return 'none';
    
    // Check metadata first (fast and reliable immediately after signup)
    if (user.userMetadata != null && user.userMetadata!['role'] == 'member') {
      return 'member';
    }
    
    try {
      // Fallback: Check if this auth user is a member in DB
      final memberCheck = await _client.from('members').select('id').eq('auth_id', user.id).maybeSingle();
      if (memberCheck != null) {
        return 'member';
      }
    } catch (e) {
      print('getUserRole error: $e');
    }
    return 'owner';
  }

  // Member signs up / claims account
  Future<void> claimMemberAccount(String memberCode, String password) async {
    final email = "$memberCode@member.profitness.com";
    
    // 1. Sign up as a new auth user with member metadata
    try {
      final res = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'role': 'member'},
      );
      
      if (res.user == null) {
        throw Exception('Failed to create account.');
      }
    } on AuthException catch (e) {
      if (e.message.toLowerCase().contains('already registered') || e.code == 'user_already_exists') {
        throw Exception('This account is already set up. Please go back and use the LOGIN button.');
      }
      rethrow;
    }

    // 2. Call RPC to link this new auth user to the member record
    try {
      await _client.rpc('claim_member_account', params: {'p_member_code': memberCode});
    } catch (e) {
      // If linking fails, we should probably delete the auth user or warn them.
      throw Exception('Could not link account. Make sure the registration number is correct and not already claimed. ($e)');
    }
  }

  // Member login
  Future<void> loginMember(String memberCode, String password) async {
    final email = "$memberCode@member.profitness.com";
    final res = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    
    if (res.user != null) {
      final memberCheck = await _client.from('members').select('expiry_date').eq('auth_id', res.user!.id).maybeSingle();
      
      if (memberCheck == null) {
        await _client.auth.signOut();
        throw Exception('Your account has been removed. Please contact the gym owner.');
      }
      
      final expiryStr = memberCheck['expiry_date'];
      if (expiryStr != null) {
        final expiry = DateTime.tryParse(expiryStr.toString());
        if (expiry != null) {
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          final expiryDate = DateTime(expiry.year, expiry.month, expiry.day);
          
          if (expiryDate.isBefore(today)) {
            await _client.auth.signOut();
            throw Exception('Please renew your membership and then login.');
          }
        }
      }
    }
  }

  // Get logged-in member's profile
  Future<Map<String, dynamic>> getMemberProfile() async {
    final uid = _userId;
    if (uid == null) throw Exception('Not logged in');
    
    final data = await _client.from('members').select().eq('auth_id', uid).single();
    return data;
  }
}

final supabaseService = SupabaseService();
