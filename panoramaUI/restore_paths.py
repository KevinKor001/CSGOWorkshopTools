#!/usr/bin/env python3
"""
Converts directory structure back to flat backslash-separated file names.
Run this from the root directory (e.g., panorama.org/panorama)
"""

import os
import shutil
from pathlib import Path

def restore_backslash_paths():
    root_dir = Path.cwd()
    
    # Walk through all subdirectories
    for root, dirs, files in os.walk(root_dir):
        root_path = Path(root)
        
        for file in files:
            file_path = root_path / file
            
            # Get relative path from root
            rel_path = file_path.relative_to(root_dir)
            
            # Convert forward slashes to backslashes for the filename
            new_filename = str(rel_path).replace('/', '\\')
            new_path = root_dir / new_filename
            
            # Only move if the filename changed
            if file_path != new_path:
                print(f"Moving: {rel_path} -> {new_filename}")
                shutil.move(str(file_path), str(new_path))
    
    # Remove empty directories
    for root, dirs, files in os.walk(root_dir, topdown=False):
        for dir_name in dirs:
            dir_path = Path(root) / dir_name
            try:
                if dir_path.is_dir() and not any(dir_path.iterdir()):
                    print(f"Removing empty directory: {dir_path}")
                    dir_path.rmdir()
            except OSError:
                pass
    
    print("\nRestoration complete!")

if __name__ == "__main__":
    restore_backslash_paths()
