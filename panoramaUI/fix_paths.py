#!/usr/bin/env python3
"""
Converts backslash-separated file names to proper directory structure.
Run this from the directory containing the files with backslash names.
"""

import os
import shutil
from pathlib import Path

def convert_backslash_paths():
    current_dir = Path.cwd()
    
    # Get all files in current directory
    for item in current_dir.iterdir():
        if item.is_file():
            # Check if filename contains backslash
            if '\\' in item.name:
                # Convert backslashes to forward slashes
                new_path = current_dir / item.name.replace('\\', '/')
                
                # Create parent directories if needed
                new_path.parent.mkdir(parents=True, exist_ok=True)
                
                # Move the file
                print(f"Moving: {item.name} -> {new_path}")
                shutil.move(str(item), str(new_path))
    
    print("\nConversion complete!")

if __name__ == "__main__":
    # Allow passing directory as argument
    import sys
    if len(sys.argv) > 1:
        os.chdir(sys.argv[1])
    convert_backslash_paths()
