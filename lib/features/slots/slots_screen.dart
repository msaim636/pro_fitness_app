import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';

class SlotsScreen extends StatefulWidget {
  const SlotsScreen({super.key});

  @override
  State<SlotsScreen> createState() => _SlotsScreenState();
}

class _SlotsScreenState extends State<SlotsScreen> {
  static const Color bgColor = Color(0xFF0A0A0A);
  static const Color cardColor = Color(0xFF1C1C1E);
  static const Color orangeColor = Color(0xFFFF5722);
  
  int _selectedDayIndex = 0;
  
  final List<String> days = ['Today', 'Tomorrow', 'Thu', 'Fri', 'Sat', 'Sun']; 
  
  bool _isLoading = true;
  List<Map<String, dynamic>> _slots = [];

  @override
  void initState() {
    super.initState();
    _loadSlots();
  }

  DateTime _getSelectedDate() {
    return DateTime.now().add(Duration(days: _selectedDayIndex));
  }

  Future<void> _loadSlots() async {
    setState(() => _isLoading = true);
    try {
      final date = _getSelectedDate();
      final slots = await supabaseService.getSlots(date);
      if (mounted) {
        setState(() {
          _slots = slots;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        title: const Text('Ladies Slots', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24)),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: orangeColor),
            onPressed: _loadSlots,
          )
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          // Horizontal Day Selector
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: days.length,
              itemBuilder: (context, index) {
                final isSelected = index == _selectedDayIndex;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDayIndex = index;
                    });
                    _loadSlots();
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? orangeColor : cardColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        days[index],
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white54,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          // Slots List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: orangeColor))
                : _slots.isEmpty
                    ? const Center(child: Text('No slots available', style: TextStyle(color: Colors.white54)))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _slots.length,
                        itemBuilder: (context, index) {
                          return _buildSlotCard(_slots[index]);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlotCard(Map<String, dynamic> slot) {
    final int booked = slot['booked_count'] ?? 0;
    final int capacity = slot['capacity'] ?? 20;
    final double progress = (booked / capacity).clamp(0.0, 1.0);
    final bool isFull = booked >= capacity;

    final String timeStr = "${slot['start_time'].toString().substring(0,5)} - ${slot['end_time'].toString().substring(0,5)}";

    return GestureDetector(
      onTap: () {
        _showSlotDetails(slot);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ]
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: orangeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    timeStr,
                    style: const TextStyle(color: orangeColor, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
                if (isFull)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('FULL', style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFA8E063).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('${capacity - booked} Left', style: const TextStyle(color: Color(0xFFA8E063), fontSize: 10, fontWeight: FontWeight.bold)),
                  )
              ],
            ),
            const SizedBox(height: 16),
            Text(slot['name'], style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person_outline, color: Colors.white54, size: 16),
                const SizedBox(width: 6),
                Text('Instructor: ${slot['instructor_name']}', style: const TextStyle(color: Colors.white54, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Capacity', style: TextStyle(color: Colors.white54, fontSize: 12)),
                          Text('$booked / $capacity', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.white.withValues(alpha: 0.05),
                          valueColor: AlwaysStoppedAnimation<Color>(isFull ? Colors.red : const Color(0xFFA8E063)),
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 14),
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  void _showSlotDetails(Map<String, dynamic> slot) {
    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) {
        return _SlotDetailsSheet(slot: slot, date: _getSelectedDate(), onBookingAdded: _loadSlots);
      },
    );
  }
}

class _SlotDetailsSheet extends StatefulWidget {
  final Map<String, dynamic> slot;
  final DateTime date;
  final VoidCallback onBookingAdded;

  const _SlotDetailsSheet({required this.slot, required this.date, required this.onBookingAdded});

  @override
  State<_SlotDetailsSheet> createState() => _SlotDetailsSheetState();
}

class _SlotDetailsSheetState extends State<_SlotDetailsSheet> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _bookings = [];

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() => _isLoading = true);
    try {
      final data = await supabaseService.getSlotBookingsDetails(widget.slot['id'], widget.date);
      if (mounted) {
        setState(() {
          _bookings = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _addBooking() async {
    final allMembers = await supabaseService.getMembers();
    // Only show active female members
    final ladies = allMembers.where((m) => m['gender'] == 'female' && m['status'] == 'active').toList();

    if (!mounted) return;
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1C1C1E),
          title: const Text('Select Member', style: TextStyle(color: Colors.white)),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: ListView.builder(
              itemCount: ladies.length,
              itemBuilder: (context, index) {
                final m = ladies[index];
                return ListTile(
                  title: Text(m['name'], style: const TextStyle(color: Colors.white)),
                  subtitle: Text(m['member_code'], style: const TextStyle(color: Colors.white54)),
                  onTap: () async {
                    Navigator.pop(context); // close dialog
                    setState(() => _isLoading = true);
                    try {
                      await supabaseService.addBooking(widget.slot['id'], m['id'], widget.date);
                      widget.onBookingAdded();
                      _loadBookings();
                    } catch (e) {
                      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                      setState(() => _isLoading = false);
                    }
                  },
                );
              },
            ),
          ),
        );
      }
    );
  }

  void _removeBooking(String bookingId) async {
    try {
      setState(() => _isLoading = true);
      await supabaseService.removeBooking(bookingId);
      widget.onBookingAdded();
      _loadBookings();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final slot = widget.slot;
    final timeStr = "${slot['start_time'].toString().substring(0,5)} - ${slot['end_time'].toString().substring(0,5)}";

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(slot['name'], style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(timeStr, style: const TextStyle(color: Color(0xFFFF5722), fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          const Text('Booked Members', style: TextStyle(color: Colors.white54, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading 
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF5722)))
                : _bookings.isEmpty
                    ? const Center(child: Text('No bookings yet.', style: TextStyle(color: Colors.white54)))
                    : ListView.builder(
                        itemCount: _bookings.length,
                        itemBuilder: (context, index) {
                          final b = _bookings[index];
                          final member = b['members'] ?? {};
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              backgroundColor: Colors.white.withValues(alpha: 0.1),
                              child: const Icon(Icons.person, color: Colors.white70),
                            ),
                            title: Text(member['name'] ?? 'Unknown', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            subtitle: Text(member['plan_type'] ?? '', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                            trailing: IconButton(
                              icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                              onPressed: () => _removeBooking(b['id']),
                            ),
                          );
                        },
                      ),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF5722),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _addBooking,
              child: const Text('Add Booking', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
