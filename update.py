import re

file_path = 'lib/features/slots/slots_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    code = f.read()

# 1. Fix gender
code = code.replace(
    "final ladies = allMembers.where((m) => m['gender'] == 'female' && m['status'] == 'active').toList();",
    "final ladies = allMembers.where((m) => str(m['gender']).lower() == 'female' && m['status'] == 'active').toList();".replace('str(', '').replace(').lower()', '?.toString().toLowerCase()')
)

# 2. Add FAB
fab = '''      floatingActionButton: FloatingActionButton(
        backgroundColor: orangeColor,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _showSlotDialog(null),
      ),
      body: Column('''
code = code.replace('      body: Column(', fab)

# 3. Add _showSlotDialog
dialog = '''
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
                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ' + e.toString())));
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
                    'start_time': startCtrl.text + ':00',
                    'end_time': endCtrl.text + ':00',
                    'capacity': int.parse(capacityCtrl.text),
                  };
                  if (isEdit) {
                    await supabaseService.updateSlot(slot['id'], data);
                  } else {
                    await supabaseService.createSlot(data);
                  }
                  _loadSlots();
                } catch (e) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ' + e.toString())));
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

  Widget _buildSlotCard'''
code = code.replace('  Widget _buildSlotCard', dialog)

# 4. Replace the Slot Name with a Row in _buildSlotCard
card_name = "Text(slot['name'], style: GoogleFonts.bebasNeue(color: Colors.white, fontSize: 22, letterSpacing: 1.0)),"
card_name_replacement = '''Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(slot['name'], style: GoogleFonts.bebasNeue(color: Colors.white, fontSize: 22, letterSpacing: 1.0)),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.white54, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => _showSlotDialog(slot),
                ),
              ],
            ),'''
# Only replace the first occurrence which is in _buildSlotCard (not _SlotDetailsSheet)
code = code.replace(card_name, card_name_replacement, 1)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(code)

