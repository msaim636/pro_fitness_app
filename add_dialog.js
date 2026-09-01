const fs = require('fs');
const file = 'lib/features/slots/slots_screen.dart';
let code = fs.readFileSync(file, 'utf8');

const fab = \      floatingActionButton: FloatingActionButton(
        backgroundColor: orangeColor,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _showSlotDialog(null),
      ),
      body: Column(\;

code = code.replace('      body: Column(', fab);

const dialogCode = \
  void _showSlotDialog(Map<String, dynamic>? slot) {
    final isEdit = slot != null;
    final nameCtrl = TextEditingController(text: isEdit ? slot['name'] : '');
    final instructorCtrl = TextEditingController(text: isEdit ? slot['instructor_name'] : '');
    final startCtrl = TextEditingController(text: isEdit ? slot['start_time'].toString().substring(0,5) : '09:00');
    final endCtrl = TextEditingController(text: isEdit ? slot['end_time'].toString().substring(0,5) : '10:00');
    final capacityCtrl = TextEditingController(text: isEdit ? slot['capacity'].toString() : '20');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: Text(isEdit ? 'Edit Slot' : 'Add New Slot', style: GoogleFonts.bebasNeue(color: Colors.white, fontSize: 24, letterSpacing: 1.0)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Slot Name', labelStyle: TextStyle(color: Colors.white54))),
                TextField(controller: instructorCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Instructor Name', labelStyle: TextStyle(color: Colors.white54))),
                TextField(controller: startCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Start Time (HH:MM)', labelStyle: TextStyle(color: Colors.white54))),
                TextField(controller: endCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'End Time (HH:MM)', labelStyle: TextStyle(color: Colors.white54))),
                TextField(controller: capacityCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Capacity', labelStyle: TextStyle(color: Colors.white54))),
              ],
            ),
          ),
          actions: [
            if (isEdit)
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  setState(() => _isLoading = true);
                  try {
                    await supabaseService.deleteSlot(slot['id']);
                    _loadSlots();
                  } catch (e) {
                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: \')));
                    setState(() => _isLoading = false);
                  }
                },
                child: const Text('Delete', style: TextStyle(color: Colors.red)),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                setState(() => _isLoading = true);
                try {
                  final data = {
                    'name': nameCtrl.text,
                    'instructor_name': instructorCtrl.text,
                    'start_time': "\:00",
                    'end_time': "\:00",
                    'capacity': int.parse(capacityCtrl.text),
                  };
                  if (isEdit) {
                    await supabaseService.updateSlot(slot['id'], data);
                  } else {
                    await supabaseService.createSlot(data);
                  }
                  _loadSlots();
                } catch (e) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: \')));
                  setState(() => _isLoading = false);
                }
              },
              child: const Text('Save', style: TextStyle(color: orangeColor)),
            ),
          ],
        );
      }
    );
  }

  Widget _buildSlotCard\;

code = code.replace('  Widget _buildSlotCard', dialogCode);

fs.writeFileSync(file, code);
