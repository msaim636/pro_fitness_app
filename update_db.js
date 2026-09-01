const fs = require('fs');
const file = 'lib/services/supabase_service.dart';
let code = fs.readFileSync(file, 'utf8');

const slotMethods = \  Future<void> createSlot(Map<String, dynamic> slotData) async {
    slotData['user_id'] = _userId;
    await _client.from('slots').insert(slotData);
  }

  Future<void> updateSlot(String slotId, Map<String, dynamic> slotData) async {
    await _client.from('slots').update(slotData).eq('id', slotId).eq('user_id', _userId!);
  }

  Future<void> deleteSlot(String slotId) async {
    await _client.from('slots').delete().eq('id', slotId).eq('user_id', _userId!);
  }

  Future<void> addBooking\;

code = code.replace('  Future<void> addBooking', slotMethods);

const addBookingTarget = \  Future<void> addBooking(String slotId, String memberId, DateTime date) async {
    final dateStr = "\-\-\";
    await _client.from('slot_bookings').insert({
      'time_slot_id': slotId,
      'member_id': memberId,
      'booking_date': dateStr,
      'user_id': _userId,
    });
  }\;

const addBookingReplacement = \  Future<void> addBooking(String slotId, String memberId, DateTime date) async {
    final dateStr = "\-\-\";
    
    final existing = await _client.from('slot_bookings').select().eq('time_slot_id', slotId).eq('member_id', memberId).eq('booking_date', dateStr).eq('user_id', _userId!);
    if (existing.isNotEmpty) throw Exception('Member already booked in this slot');

    final slotData = await _client.from('slots').select('capacity').eq('id', slotId).single();
    final capacity = slotData['capacity'] ?? 20;

    final bookings = await _client.from('slot_bookings').select('id').eq('time_slot_id', slotId).eq('booking_date', dateStr).eq('user_id', _userId!);
    if (bookings.length >= capacity) throw Exception('Slot is full');

    await _client.from('slot_bookings').insert({
      'time_slot_id': slotId,
      'member_id': memberId,
      'booking_date': dateStr,
      'user_id': _userId,
    });
  }\;

code = code.replace(addBookingTarget, addBookingReplacement);

fs.writeFileSync(file, code);
