const fs = require('fs');
const file = 'lib/features/registration/registration_screen.dart';
let code = fs.readFileSync(file, 'utf8');

const target = \      appBar: AppBar(
        title: const Text('Add New Member', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: bgColor,
        iconTheme: const IconThemeData(color: orangeColor),
      ),\;

const replacement = \      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0, top: 8.0, bottom: 8.0),
          child: InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFF1C1C1E),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            ),
          ),
        ),
        title: Text('ADD NEW MEMBER', style: GoogleFonts.bebasNeue(color: Colors.white, fontSize: 28, letterSpacing: 1.0)),
      ),\;

code = code.replace(target, replacement);
fs.writeFileSync(file, code);
