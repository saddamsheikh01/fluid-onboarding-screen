#!/usr/bin/env python3
"""
Image Renaming Script for Fluid Onboarding App
This script renames your existing images to match the new color theme.
"""

import os
import shutil

def rename_images():
    """Rename images to match the new color theme"""
    
    # Define the mapping of old names to new names
    image_mapping = {
        # Background images
        'Bg-Red.png': 'Bg-Purple.png',
        'Bg-Yellow.png': 'Bg-Teal.png', 
        'Bg-Blue.png': 'Bg-Orange.png',
        
        # Illustration images
        'Illustration-Red.png': 'Illustration-Purple.png',
        'Illustration-Yellow.png': 'Illustration-Teal.png',
        'Illustration-Blue.png': 'Illustration-Orange.png',
        
        # Slider images
        'Slider-Red.png': 'Slider-Purple.png',
        'Slider-Yellow.png': 'Slider-Teal.png',
        'Slider-Blue.png': 'Slider-Orange.png',
        
        # Sun images
        'Sun-Red.png': 'Sun-Purple.png',
        'Sun-Yellow.png': 'Sun-Orange.png',
    }
    
    images_dir = 'images'
    
    if not os.path.exists(images_dir):
        print(f"Error: {images_dir} directory not found!")
        return
    
    print("Starting image renaming process...")
    print("=" * 50)
    
    for old_name, new_name in image_mapping.items():
        old_path = os.path.join(images_dir, old_name)
        new_path = os.path.join(images_dir, new_name)
        
        if os.path.exists(old_path):
            try:
                # Create backup first
                backup_path = os.path.join(images_dir, f"backup_{old_name}")
                shutil.copy2(old_path, backup_path)
                print(f"✓ Created backup: {backup_path}")
                
                # Rename the file
                os.rename(old_path, new_path)
                print(f"✓ Renamed: {old_name} → {new_name}")
                
            except Exception as e:
                print(f"✗ Error renaming {old_name}: {e}")
        else:
            print(f"⚠ File not found: {old_name}")
    
    print("=" * 50)
    print("Image renaming completed!")
    print("Backup files have been created with 'backup_' prefix.")
    print("\nNote: You may want to edit the images to match the new colors:")
    print("- Purple theme: Deep purple/indigo colors")
    print("- Teal theme: Blue-green/teal colors") 
    print("- Orange theme: Warm orange/amber colors")

if __name__ == "__main__":
    rename_images()
