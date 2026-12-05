import os
import re
import subprocess
import json

def replace_colors(directory):
    for root, dirs, files in os.walk(directory):
        for file in files:
            if file.endswith('.dart'):
                filepath = os.path.join(root, file)
                with open(filepath, 'r', encoding='utf-8') as f:
                    content = f.read()

                # Remove static const Color bgColor and cardColor declarations
                content = re.sub(r'static const Color bgColor = Color\(0xFF0A0A0A\);\n?', '', content)
                content = re.sub(r'static const Color cardColor = Color\(0xFF1C1C1E\);\n?', '', content)
                content = re.sub(r'const cardColor = Color\(0xFF1C1C1E\);\n?', '', content)

                # Replace usages
                content = re.sub(r'\bbgColor\b', 'Theme.of(context).scaffoldBackgroundColor', content)
                content = re.sub(r'\bcardColor\b', 'Theme.of(context).cardColor', content)
                content = re.sub(r'const Color\(0xFF0A0A0A\)', 'Theme.of(context).scaffoldBackgroundColor', content)
                content = re.sub(r'Color\(0xFF0A0A0A\)', 'Theme.of(context).scaffoldBackgroundColor', content)
                content = re.sub(r'const Color\(0xFF1C1C1E\)', 'Theme.of(context).cardColor', content)
                content = re.sub(r'Color\(0xFF1C1C1E\)', 'Theme.of(context).cardColor', content)
                
                # Colors.white used in text and icons should be Theme.of(context).colorScheme.onSurface, but it's tricky.
                # Only replacing explicit gray colors
                content = re.sub(r'const Color\(0xFF8E8E93\)', 'Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey', content)
                content = re.sub(r'Color\(0xFF8E8E93\)', 'Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey', content)

                with open(filepath, 'w', encoding='utf-8') as f:
                    f.write(content)

def fix_const_errors(directory):
    for _ in range(5): # run a few passes to fix cascaded consts
        result = subprocess.run(['dart', 'analyze', '--format=machine', directory], capture_output=True, text=True)
        lines = result.stdout.split('\n')
        
        errors_found = False
        for line in lines:
            if not line.strip(): continue
            parts = line.split('|')
            if len(parts) > 7:
                severity = parts[0]
                error_type = parts[1]
                error_code = parts[2]
                filepath = parts[3]
                line_num = int(parts[4]) - 1
                col_num = int(parts[5]) - 1
                
                if error_code in ['non_constant_default_value', 'invalid_constant', 'const_with_non_constant_argument']:
                    errors_found = True
                    with open(filepath, 'r', encoding='utf-8') as f:
                        file_lines = f.readlines()
                    
                    if 0 <= line_num < len(file_lines):
                        # try to remove 'const ' from the line
                        file_lines[line_num] = re.sub(r'\bconst \b', '', file_lines[line_num])
                        
                    with open(filepath, 'w', encoding='utf-8') as f:
                        f.writelines(file_lines)
                        
        if not errors_found:
            break

if __name__ == "__main__":
    replace_colors("pro_fitness_app/lib")
    fix_const_errors("pro_fitness_app/lib")
    
    # Also do member_app, staff_app, admin_app
    replace_colors("admin_app/lib")
    fix_const_errors("admin_app/lib")
    replace_colors("member_app/lib")
    fix_const_errors("member_app/lib")
    replace_colors("staff_app/lib")
    fix_const_errors("staff_app/lib")
