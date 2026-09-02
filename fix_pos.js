const fs = require('fs');
const file = 'lib/features/check_in/check_in_screen.dart';
let code = fs.readFileSync(file, 'utf8');

// Replace the build method start to wrap Stack with LayoutBuilder
code = code.replace(
  '  Widget build(BuildContext context) {\n    return Scaffold(\n      backgroundColor: bgColor,\n      body: Stack(',
  '  Widget build(BuildContext context) {\n    return Scaffold(\n      backgroundColor: bgColor,\n      body: LayoutBuilder(\n        builder: (context, constraints) {\n          return Stack('
);

// Close LayoutBuilder at the end of build method
let buildEnd = code.indexOf('    );\n  }\n\n  void _closeCard()');
code = code.substring(0, buildEnd) + '          );\n        },\n      ),\n' + code.substring(buildEnd);

// Fix the positioned element
code = code.replace(
\          // 5. Result Cards (Positioned exactly below scanner)
          LayoutBuilder(
            builder: (context, constraints) {
              return Positioned(
                top: (constraints.maxHeight / 2) + 70, // safely below the center scanner box
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    if (_scanState == ScanState.success && _scannedMember != null)
                      _buildSuccessCard(),
                    if (_scanState == ScanState.error)
                      _buildErrorCard(),
                    if (_scanState == ScanState.processing)
                      _buildProcessingCard(),
                  ],
                ),
              );
            }
          ),\,
\          // 5. Result Cards (Positioned exactly below scanner)
          Positioned(
            top: (constraints.maxHeight / 2) + 70, // safely below the center scanner box
            left: 0,
            right: 0,
            child: Column(
              children: [
                if (_scanState == ScanState.success && _scannedMember != null)
                  _buildSuccessCard(),
                if (_scanState == ScanState.error)
                  _buildErrorCard(),
                if (_scanState == ScanState.processing)
                  _buildProcessingCard(),
              ],
            ),
          ),\
);

fs.writeFileSync(file, code);
