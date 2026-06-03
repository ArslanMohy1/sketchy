import os
import re

def fix_lints():
    # Fix app_routes.dart constant names warning
    routes_file = 'lib/routes/app_routes.dart'
    if os.path.exists(routes_file):
        with open(routes_file, 'r') as f:
            content = f.read()
        if '// ignore_for_file: constant_identifier_names' not in content:
            content = '// ignore_for_file: constant_identifier_names\n' + content
        with open(routes_file, 'w') as f:
            f.write(content)

    # Fix unused imports
    image_proc_file = 'lib/core/utils/image_processing.dart'
    if os.path.exists(image_proc_file):
        with open(image_proc_file, 'r') as f:
            content = f.read()
        content = re.sub(r"import 'dart:typed_data';\n?", "", content)
        with open(image_proc_file, 'w') as f:
            f.write(content)

    calig_file = 'lib/features/calligraphy/calligraphy_editor_view.dart'
    if os.path.exists(calig_file):
        with open(calig_file, 'r') as f:
            content = f.read()
        content = re.sub(r"import 'dart:ui';\n?", "", content)
        with open(calig_file, 'w') as f:
            f.write(content)

    # Replace withOpacity with withValues
    for root, _, files in os.walk('lib'):
        for file in files:
            if file.endswith('.dart'):
                path = os.path.join(root, file)
                with open(path, 'r') as f:
                    content = f.read()
                
                # Replace withOpacity
                content = re.sub(r'\.withOpacity\((.*?)\)', r'.withValues(alpha: \1)', content)
                
                # Replace translate/scale in tracing workspace
                if file == 'tracing_workspace_view.dart':
                    content = re.sub(r'\.\.translate\(', r'..translateByDouble(', content)
                    content = re.sub(r'\.\.scale\(', r'..scaleByDouble(', content)

                with open(path, 'w') as f:
                    f.write(content)

fix_lints()
