import os
import re

def process_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        lines = f.readlines()
        
    changed = False
    for i, line in enumerate(lines):
        if 'Theme.of(context)' in line and 'const ' in line:
            # We remove `const ` if the line now has Theme.of(context) which is not constant.
            # E.g. `backgroundColor: const Theme.of(context)...` -> wait, it would be `const Padding(..., color: Theme.of(context)...)`
            # We will just strip all `const ` from lines that contain Theme.of(context)
            new_line = re.sub(r'\bconst \b', '', line)
            if new_line != line:
                lines[i] = new_line
                changed = True

    if changed:
        with open(filepath, 'w', encoding='utf-8') as f:
            f.writelines(lines)

def process_directory(directory):
    for root, dirs, files in os.walk(directory):
        for file in files:
            if file.endswith('.dart'):
                filepath = os.path.join(root, file)
                process_file(filepath)

if __name__ == "__main__":
    apps = ['pro_fitness_app', 'admin_app', 'member_app', 'staff_app']
    for app in apps:
        app_dir = os.path.join(app, 'lib')
        if os.path.exists(app_dir):
            process_directory(app_dir)
