#!/usr/bin/env python3
"""
Автоматизований скрипт для компіляції та розгортання Minecraft моду
Компілює мод через Gradle і копіює готовий JAR у папку модів
"""

import os
import sys
import shutil
import subprocess
import winreg
from pathlib import Path



def find_java_21():
    """
    Automatically finds Java 21 on the current computer.
    Searches JAVA_HOME env var, common paths, and Windows registry.
    Returns JDK directory path or None.
    """
    import os
    java_home = os.environ.get('JAVA_HOME')
    if java_home and os.path.exists(os.path.join(java_home, 'bin', 'java.exe')):
        print(f'  Found Java via JAVA_HOME: {java_home}')
        return java_home

    user_profile = os.environ.get('USERPROFILE', '')
    common_paths = [
        r'C:\Program Files\Java\jdk-21',
        r'C:\Program Files\Java\jdk-21.x',
        r'C:\Program Files\Eclipse Adoptium\jdk-21',
        r'C:\Program Files\Eclipse Adoptium\jdk-21.x',
        os.path.join(user_profile, r'AppData\Local\Programs\Java\jdk-21'),
        os.path.join(user_profile, r'AppData\Local\Programs\Java\jdk-21.x'),
        r'C:\Program Files\Java\jre-21',
        os.path.join(user_profile, r'AppData\Local\Programs\Java\jre-21'),
    ]
    for path in common_paths:
        if os.path.exists(os.path.join(path, 'bin', 'java.exe')):
            print(f'  Found Java via common path: {path}')
            return path

    reg_paths = [
        (winreg.HKEY_LOCAL_MACHINE, r'SOFTWARE\JavaSoft\Java Development Kit'),
        (winreg.HKEY_LOCAL_MACHINE, r'SOFTWARE\JavaSoft\JDK'),
        (winreg.HKEY_LOCAL_MACHINE, r'SOFTWARE\Eclipse Adoptium\JDK'),
    ]
    for hkey, reg_path in reg_paths:
        try:
            with winreg.OpenKey(hkey, reg_path) as key:
                for i in range(winreg.QueryInfoKey(key)[0]):
                    version_name = winreg.EnumKey(key, i)
                    if version_name.startswith('21'):
                        try:
                            with winreg.OpenKey(key, version_name) as ver_key:
                                java_home, _ = winreg.QueryValueEx(ver_key, 'JavaHome')
                                if java_home and os.path.exists(os.path.join(java_home, 'bin', 'java.exe')):
                                    print(f'  Found Java via registry: {java_home}')
                                    return java_home
                        except (FileNotFoundError, OSError):
                            continue
        except (FileNotFoundError, OSError):
            continue

    return None

def main():
    # Визначаємо шляхи
    root_dir = Path(__file__).parent
    mod_dir = root_dir / 'mod_1_21_4'
    build_dir = mod_dir / 'build' / 'libs'
    minecraft_dir = root_dir / 'minecraft'
    mods_dir = minecraft_dir / 'mods'
    
    print("=" * 60)
    print("🔨 Minecraft Mod - Build & Deploy")
    print("=" * 60)
    
    # Перевірка наявності мод-проекту
    if not mod_dir.exists():
        print(f"❌ Папка мода не знайдена: {mod_dir}")
        sys.exit(1)
    
    # Автовиявлення Java 21 та налаштування JAVA_HOME
    print("\n🔍 Пошук Java 21...")
    java_home = find_java_21()
    if java_home:
        os.environ['JAVA_HOME'] = java_home
        java_bin = os.path.join(java_home, 'bin')
        os.environ['PATH'] = java_bin + os.pathsep + os.environ.get('PATH', '')
        print(f"  JAVA_HOME встановлено: {java_home}")
    else:
        print("  ⚠️ Java 21 не знайдено автоматично!")
        print("     Будь ласка, встановіть Java 21 або задайте змінну JAVA_HOME.")

    # Крок 1: Очистка попередніх збірок
    print("\n📦 Крок 1: Підготовка...")
    if build_dir.exists():
        print(f"  Видаляю старі збірки: {build_dir}")
        shutil.rmtree(build_dir)
    
    # Крок 2: Компіляція
    print("\n🔨 Крок 2: Компіляція моду...")
    try:
        result = subprocess.run(
            ['gradlew.bat', 'clean', 'build', '--no-daemon'],
            cwd=str(mod_dir),
            capture_output=False,
            text=True,
            env=os.environ
        )
        
        if result.returncode != 0:
            print("❌ Помилка при компіляції!")
            sys.exit(1)
        
        print("✅ Компіляція успішна!")
    except Exception as e:
        print(f"❌ Помилка запуску Gradle: {e}")
        sys.exit(1)
    
    # Крок 3: Пошук готового JAR
    print("\n🔍 Крок 3: Пошук готового JAR...")
    jar_files = list(build_dir.glob('mod_1_21_4-*.jar'))
    if not jar_files:
        print(f"❌ JAR файл не знайдений в {build_dir}")
        sys.exit(1)
    
    # Беремо останній створений JAR
    jar_file = sorted(jar_files)[-1]
    print(f"  Знайдений JAR: {jar_file.name}")
    
    # Крок 4: Розгортання (копіювання)
    print("\n📂 Крок 4: Розгортання...")
    os.makedirs(mods_dir, exist_ok=True)
    
    dest_jar = mods_dir / jar_file.name
    print(f"  Копіюю в: {mods_dir}")
    
    # Видаляємо старою версію, якщо існує
    if dest_jar.exists():
        print(f"  Видаляю стару версію: {dest_jar.name}")
        os.remove(dest_jar)
    
    try:
        shutil.copy2(jar_file, dest_jar)
        print(f"✅ Мод успішно розгорнуто: {dest_jar.name}")
    except Exception as e:
        print(f"❌ Помилка при копіюванні: {e}")
        sys.exit(1)
    
    # Крок 5: Завершення
    print("\n" + "=" * 60)
    print("✅ ГОТОВО! Мод готовий до запуску в Minecraft")
    print("=" * 60)
    print(f"\n📍 Шлях до моду: {dest_jar}")
    print(f"🎮 Запустіть fabric_start.bat для початку гри\n")
    
    input("Натисніть Enter для завершення...")

if __name__ == '__main__':
    main()
