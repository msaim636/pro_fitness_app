import json
import os

log_path = r"C:\Users\hp\.gemini\antigravity\brain\c29852ac-322e-46a0-b0b8-2c3b57a2175a\.system_generated\logs\transcript_full.jsonl"
file_path = "lib/services/supabase_service.dart"

with open(log_path, 'r', encoding='utf-8') as f:
    lines = f.readlines()

# We need the most recent state of the file before my bad replace.
# Is the file state backed up anywhere?
# The IDE extension usually keeps local history. Let's check VS Code local history.
# For now, let's just write a script to look at the last time the file was fully printed, or diffs.

# Actually, the file was committed to `temp` BEFORE I did all my work.
# Wait, if I am doing this in a new agent session, how did the file get all those updates?
# I DID the updates TODAY in the earlier prompt!
# So ALL my updates are in the transcript via `replace_file_content` calls!
# I can just re-apply all `replace_file_content` calls from today!
# Let's read the file from `temp` commit, and apply all successful `replace_file_content` patches in order.

content = ""
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

for line in lines:
    try:
        data = json.loads(line)
        if data.get('source') == 'MODEL' and data.get('type') == 'PLANNER_RESPONSE':
            calls = data.get('tool_calls', [])
            for call in calls:
                if call.get('name') == 'replace_file_content':
                    args = call.get('args', {})
                    if 'supabase_service.dart' in args.get('TargetFile', ''):
                        target = args.get('TargetContent', '')
                        replacement = args.get('ReplacementContent', '')
                        if target in content:
                            content = content.replace(target, replacement)
                            print(f"Applied patch: {args.get('Description')}")
    except:
        pass

with open("lib/services/supabase_service_recovered.dart", 'w', encoding='utf-8') as f:
    f.write(content)
print("Recovered file written to lib/services/supabase_service_recovered.dart")
