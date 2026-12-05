import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:intl/intl.dart';

import '../../services/supabase_service.dart';

class MemberSlotBookingScreen extends ConsumerStatefulWidget {
  const MemberSlotBookingScreen({super.key});

  @override
  ConsumerState<MemberSlotBookingScreen> createState() =>
      _MemberSlotBookingScreenState();
}

class _MemberSlotBookingScreenState
    extends ConsumerState<MemberSlotBookingScreen> {
  DateTime _selectedDate = DateTime.now();
  List<Map<String, dynamic>> _slots = [];
  Map<String, String>? _memberBookingSlotId; // Maps a slot ID to booking ID for the user's current booking
  Map<String, dynamic>? _memberProfile;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Load member profile to get the member ID
      _memberProfile = await supabaseService.getMemberProfile();

      // Load all slots for the selected date
      _slots = await supabaseService.getSlots(_selectedDate);

      // Load user's bookings for this date to determine if they already booked a slot
      _memberBookingSlotId = {};

      // Find which slot the member has booked
      // Note: getSlotBookingsDetails queries for a specific slot.
      // A more optimized way is to check all slots for the user's booking, but we can do it by querying bookings for this member and date.
      // Since we don't have a dedicated method, we can iterate over slots.
      for (var slot in _slots) {
        final bookings = await supabaseService.getSlotBookingsDetails(
          slot['id'],
          _selectedDate,
        );
        for (var booking in bookings) {
          if (booking['members']['id'] == _memberProfile!['id']) {
            _memberBookingSlotId![slot['id']] = booking['id'];
          }
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _changeDate(DateTime newDate) {
    setState(() {
      _selectedDate = newDate;
    });
    _loadData();
  }

  Future<void> _bookSlot(String slotId, int capacity, int bookedCount) async {
    if (bookedCount >= capacity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'This slot is full.',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_memberBookingSlotId!.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'You have already booked a slot for this day.',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: Color(0xFFFF5722)),
        ),
      );

      await supabaseService.addBooking(
        slotId,
        _memberProfile!['id'],
        _selectedDate,
      );

      if (mounted) {
        Navigator.pop(context); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Slot booked successfully!',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
            backgroundColor: Colors.green,
          ),
        );
        _loadData();
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceAll('Exception: ', ''),
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _cancelBooking(String bookingId) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: Color(0xFFFF5722)),
        ),
      );

      await supabaseService.removeBooking(bookingId);

      if (mounted) {
        Navigator.pop(context); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Booking cancelled successfully!',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
            backgroundColor: Colors.green,
          ),
        );
        _loadData();
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceAll('Exception: ', ''),
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildDateSelector() {
    return Container(
      height: 70,
      margin: const EdgeInsets.only(bottom: 24),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 7, // Allow booking up to a week in advance
        itemBuilder: (context, index) {
          final date = DateTime.now().add(Duration(days: index));
          final isSelected =
              date.year == _selectedDate.year &&
              date.month == _selectedDate.month &&
              date.day == _selectedDate.day;

          return GestureDetector(
            onTap: () => _changeDate(date),
            child: Container(
              width: 60,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? Color(0xFFFF5722)
                    : Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? Color(0xFFFF5722) : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.10),
                  width: 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('E').format(date),
                    style: TextStyle(
                      color: isSelected ? Theme.of(context).colorScheme.onSurface : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('d').format(date),
                    style: TextStyle(
                      color: isSelected ? Theme.of(context).colorScheme.onSurface : Theme.of(context).colorScheme.onSurface,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        title: Text(
          'BOOK SLOTS',
          style: GoogleFonts.bebasNeue(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 28,
            letterSpacing: 1.2,
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDateSelector(),

            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFFF5722),
                      ),
                    )
                  : _errorMessage != null
                  ? Center(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    )
                  : _slots.isEmpty
                  ? Center(
                      child: Text(
                        'No slots available for this date',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54)),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _slots.length,
                      itemBuilder: (context, index) {
                        final slot = _slots[index];
                        final capacity = slot['capacity'] ?? 20;
                        final bookedCount = slot['booked_count'] ?? 0;
                        final isFull = bookedCount >= capacity;
                        final myBookingId = _memberBookingSlotId![slot['id']];
                        final isMyBooking = myBookingId != null;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isMyBooking
                                  ? Color(0xFFFF5722)
                                  : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.10),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    slot['name'] ?? 'Training Slot',
                                    style: TextStyle(
                                      color: Theme.of(context).colorScheme.onSurface,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isMyBooking
                                          ? const Color(0xFFFF5722)
                                                .withValues(alpha: 0.2)
                                          : isFull
                                          ? Colors.red.withValues(alpha: 0.2)
                                          : Colors.green.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      isMyBooking
                                          ? 'BOOKED'
                                          : isFull
                                          ? 'FULL'
                                          : '${capacity - bookedCount} SEATS LEFT',
                                      style: TextStyle(
                                        color: isMyBooking
                                            ? const Color(0xFFFF5722)
                                            : isFull
                                            ? Colors.red
                                            : Colors.green,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54),
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${slot['start_time']} - ${slot['end_time']}',
                                    style: TextStyle(
                                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.70),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Icon(
                                    Icons.person,
                                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54),
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    slot['instructor'] ?? 'No Instructor',
                                    style: TextStyle(
                                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.70),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                height: 44,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isMyBooking
                                        ? Colors.red.withValues(alpha: 0.2)
                                        : const Color(0xFFFF5722),
                                    foregroundColor: isMyBooking
                                        ? Colors.red
                                        : Theme.of(context).colorScheme.onSurface,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: BorderSide(
                                        color: isMyBooking
                                            ? Colors.red.withValues(alpha: 0.2)
                                            : Colors.transparent,
                                      ),
                                    ),
                                  ),
                                  onPressed: isFull && !isMyBooking
                                      ? null
                                      : () {
                                          if (isMyBooking) {
                                            _cancelBooking(myBookingId);
                                          } else {
                                            _bookSlot(
                                              slot['id'],
                                              capacity,
                                              bookedCount,
                                            );
                                          }
                                        },
                                  child: Text(
                                    isMyBooking
                                        ? 'CANCEL BOOKING'
                                        : 'BOOK THIS SLOT',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}