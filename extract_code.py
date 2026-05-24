import os, re
prompt_path = r'e:\Agri-linker\freshlink-flutter-prompt.md'
with open(prompt_path, 'r', encoding='utf-8') as f:
    text = f.read()

code_blocks = re.findall(r'```dart\n(.*?)\n```', text, re.DOTALL)
for block in code_blocks:
    lines = block.strip().split('\n')
    if lines and lines[0].startswith('// lib/'):
        file_path = lines[0].replace('// ', '').strip()
        abs_path = os.path.join(r'e:\Agri-linker\freshlink_nepal', file_path)
        os.makedirs(os.path.dirname(abs_path), exist_ok=True)
        with open(abs_path, 'w', encoding='utf-8') as out:
            out.write(block)
        print(f'Created {file_path}')
