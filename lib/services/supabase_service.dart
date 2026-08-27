import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // Add a new member and their payment
  Future<String> registerMember({
    required String name,
    required String phone,
    required String gender,
    required String planType,
    required double amount,
    required String paymentMethod,
  }) async {
    // 1. Calculate expiry date based on plan
    DateTime startDate = DateTime.now();
    DateTime expiryDate;
    
    switch (planType) {
      case 'monthly':
        expiryDate = DateTime(startDate.year, startDate.month + 1, startDate.day);
        break;
      case 'quarterly':
        expiryDate = DateTime(startDate.year, startDate.month + 3, startDate.day);
        break;
      case 'half_yearly':
        expiryDate = DateTime(startDate.year, startDate.month + 6, startDate.day);
        break;
      case 'yearly':
        expiryDate = DateTime(startDate.year + 1, startDate.month, startDate.day);
        break;
      default:
        expiryDate = DateTime(startDate.year, startDate.month + 1, startDate.day);
    }

    // 2. Generate a unique member code (e.g. PFS-timestamp)
    final memberCode = 'PFS-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';

    // 3. Insert Member
    final memberResponse = await _client.from('members').insert({
      'member_code': memberCode,
      'name': name,
      'phone': phone,
      'gender': gender,
      'plan_type': planType,
      'start_date': startDate.toIso8601String(),
      'expiry_date': expiryDate.toIso8601String(),
      'status': 'active',
    }).select().single();

    final memberId = memberResponse['id'];

    // 4. Insert Payment
    await _client.from('payments').insert({
      'member_id': memberId,
      'amount': amount,
      'method': paymentMethod,
      'plan_type': planType,
    });

    return memberCode;
  }

  // Handle QR Check-in
  Future<Map<String, dynamic>> checkInMember(String memberCode) async {
    // 1. Find member by code
    final memberList = await _client.from('members').select().eq('member_code', memberCode);
    
    if (memberList.isEmpty) {
      throw Exception('Invalid QR Code: Member not found.');
    }
    final member = memberList.first;
    final memberId = member['id'];

    // 2. Validate Expiry
    final expiryDate = DateTime.parse(member['expiry_date']);
    if (DateTime.now().isAfter(expiryDate.add(const Duration(days: 1)))) {
      throw Exception('Membership expired on ${expiryDate.toLocal().toString().split(' ')[0]}');
    }

    // 3. Duplicate Check-in validation
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day).toUtc().toIso8601String();
    
    final attendanceLogs = await _client
        .from('attendance')
        .select()
        .eq('member_id', memberId)
        .gte('check_in_time', startOfDay);

    if (attendanceLogs.isNotEmpty) {
      throw Exception('Member already checked in today!');
    }

    // 4. Log Attendance (Assuming general slot for now, slot logic can be expanded)
    await _client.from('attendance').insert({
      'member_id': memberId,
      'slot_type': member['gender'] == 'female' ? 'ladies' : 'general',
    });

    return member;
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // Add a new member and their payment
  Future<String> registerMember({
    required String name,
    required String phone,
    required String gender,
    required String planType,
    required double amount,
    required String paymentMethod,
  }) async {
    // 1. Calculate expiry date based on plan
    DateTime startDate = DateTime.now();
    DateTime expiryDate;
    
    switch (planType) {
      case 'monthly':
        expiryDate = DateTime(startDate.year, startDate.month + 1, startDate.day);
        break;
      case 'quarterly':
        expiryDate = DateTime(startDate.year, startDate.month + 3, startDate.day);
        break;
      case 'half_yearly':
        expiryDate = DateTime(startDate.year, startDate.month + 6, startDate.day);
        break;
      case 'yearly':
        expiryDate = DateTime(startDate.year + 1, startDate.month, startDate.day);
        break;
      default:
        expiryDate = DateTime(startDate.year, startDate.month + 1, startDate.day);
    }

    // 2. Generate a unique member code (e.g. PFS-timestamp)
    final memberCode = 'PFS-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';

    // 3. Insert Member
    final memberResponse = await _client.from('members').insert({
      'member_code': memberCode,
      'name': name,
      'phone': phone,
      'gender': gender,
      'plan_type': planType,
      'start_date': startDate.toIso8601String(),
      'expiry_date': expiryDate.toIso8601String(),
      'status': 'active',
    }).select().single();

    final memberId = memberResponse['id'];

    // 4. Insert Payment
    await _client.from('payments').insert({
      'member_id': memberId,
      'amount': amount,
      'method': paymentMethod,
      'plan_type': planType,
    });

    return memberCode;
  }

  // Handle QR Check-in
  Future<Map<String, dynamic>> checkInMember(String memberCode) async {
    // 1. Find member by code
    final memberList = await _client.from('members').select().eq('member_code', memberCode);
    
    if (memberList.isEmpty) {
      throw Exception('Invalid QR Code: Member not found.');
    }
    final member = memberList.first;
    final memberId = member['id'];

    // 2. Validate Expiry
    final expiryDate = DateTime.parse(member['expiry_date']);
    if (DateTime.now().isAfter(expiryDate.add(const Duration(days: 1)))) {
      throw Exception('Membership expired on ${expiryDate.toLocal().toString().split(' ')[0]}');
    }

    // 3. Duplicate Check-in validation
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day).toUtc().toIso8601String();
    
    final attendanceLogs = await _client
        .from('attendance')
        .select()
        .eq('member_id', memberId)
        .gte('check_in_time', startOfDay);

    if (attendanceLogs.isNotEmpty) {
      throw Exception('Member already checked in today!');
    }

    // 4. Log Attendance (Assuming general slot for now, slot logic can be expanded)
    await _client.from('attendance').insert({
      'member_id': memberId,
      'slot_type': member['gender'] == 'female' ? 'ladies' : 'general',
    });

    return member;
  }
  // Fetch all members
  Future<List<Map<String, dynamic>>> getMembers() async {
    return await _client.from('members').select().order('created_at', ascending: false);
  }

  // Get Dashboard Stats
  Future<Map<String, dynamic>> getDashboardStats() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day).toUtc().toIso8601String();
    final startOfMonth = DateTime(now.year, now.month, 1).toUtc().toIso8601String();

    final allMembers = await _client.from('members').select('id, status');
    int totalActive = 0;
    int totalExpired = 0;
    for (var m in allMembers) {
      if (m['status'] == 'active') totalActive++;
      else if (m['status'] == 'expired') totalExpired++;
    }

    // Check-ins Today
    final checkInsList = await _client.from('attendance').select('id').gte('check_in_time', startOfDay);
    final checkInsToday = checkInsList.length;

    // Revenue this month
    final paymentsRes = await _client.from('payments').select('amount').gte('payment_date', startOfMonth);
    double totalRevenue = 0;
    for (var payment in paymentsRes) {
      totalRevenue += (payment['amount'] ?? 0) as num;
    }

    // Dynamic max capacities / targets (could be from a settings table, hardcoding sensible defaults for UI)
    int maxCapacity = 150; // Daily capacity
    double targetRevenue = 500000; // Monthly target 5 lac
    
    // Renewals: Active / Total Members
    double renewalsPercent = 0.0;
    if (allMembers.isNotEmpty) {
      renewalsPercent = (totalActive / allMembers.length) * 100;
    }

    return {
      'total_members': allMembers.length,
      'total_active': totalActive,
    required String planType,
    required double amount,
    required String paymentMethod,
  }) async {
    // 1. Calculate new expiry date
    DateTime now = DateTime.now();
    DateTime currentExpiry = DateTime.parse(currentExpiryIso);
    
    // If the member is already expired, start from today. If active, add to current expiry.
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

    // 2. Update Members table
    await _client.from('members').update({
      'plan_type': planType,
      'expiry_date': newExpiry.toIso8601String(),
      'status': 'active', // Reset status to active
    }).eq('id', memberId);

    // 3. Insert Payment
    await _client.from('payments').insert({
      'member_id': memberId,
      'amount': amount,
      'method': paymentMethod,
      'plan_type': planType,
    });
  }

  // Fetch weekly check-ins for the graph
  Future<List<int>> getWeeklyCheckins() async {
    final now = DateTime.now();
    // Get last 7 days
    final List<int> dailyCounts = List.filled(7, 0);
    
    final sevenDaysAgo = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6)).toUtc().toIso8601String();
    
    final attendance = await _client.from('attendance')
        .select('check_in_time')
        .gte('check_in_time', sevenDaysAgo);
        
    for (var record in attendance) {
      final dateStr = record['check_in_time'] as String;
      final date = DateTime.parse(dateStr).toLocal();
      // Calculate which day index this falls into (0 is 6 days ago, 6 is today)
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
    final slotsRes = await _client.from('slots').select().order('start_time');
    final bookingsRes = await _client.from('slot_bookings').select('slot_id').eq('booking_date', dateStr);
    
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
        .eq('booking_date', dateStr);
        
    return List<Map<String, dynamic>>.from(res);
  }

  Future<void> addBooking(String slotId, String memberId, DateTime date) async {
    final dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    await _client.from('slot_bookings').insert({
      'slot_id': slotId,
      'member_id': memberId,
      'booking_date': dateStr,
    });
  }

  Future<void> removeBooking(String bookingId) async {
    await _client.from('slot_bookings').delete().eq('id', bookingId);
  }

}

final supabaseService = SupabaseService();


