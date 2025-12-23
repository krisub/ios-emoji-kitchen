#
#   split_metadata.py
#   Gboard
#   krisub@
#

import json
import os
import zipfile

# requires emoji_metadata.json.zip to be unzipped in the /gBoard folder

zip_file = "emoji_metadata.json.zip"
input_file = "emoji_metadata.json" ### [emoji-kitchen](https://github.com/xsalazar/emoji-kitchen)
output_folder = "EmojiData"

if not os.path.exists(output_folder):
    os.makedirs(output_folder)

try:
    with zipfile.ZipFile(zip_file, 'r') as zip_ref:
        zip_ref.extract(input_file)

    with open(input_file, 'r', encoding='utf-8') as f:
        whole_blob = json.load(f)
        
    data_block = whole_blob.get("data", {})
    count = 0
    
    for codepoint, emoji_data in data_block.items():
        file_name = f"{codepoint}.json"
        file_path = os.path.join(output_folder, file_name)
        
        with open(file_path, 'w', encoding='utf-8') as out:
            json.dump(emoji_data, out, ensure_ascii=False, indent=2)
            
        count += 1
        
    print(f"Created {count} tiny JSON files in the '{output_folder}' folder.")

except FileNotFoundError as e:
    print(f"Error: {e}")
except Exception as e:
    print(f"Error: {e}")
finally:
    if os.path.exists(input_file):
        os.remove(input_file)
