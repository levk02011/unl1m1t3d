# modsintegrated.py
import shutil
from pathlib import Path


def sync_mods():
    """
    Копіює додаткові моди з папки 'mods+' прямо до папки гри 'minecraft/mods'.
    """
    print("🚀 Запуск синхронізації модів...")

    root = Path(__file__).parent.resolve()
    source_dir = root / "mods+"
    mods_dir = root / "minecraft" / "mods"

    print(f"📂 Папка-джерело: {source_dir}")
    print(f"📁 Папка призначення: {mods_dir}")

    if not source_dir.is_dir():
        print(f"❌ Помилка: Папка-джерело '{source_dir}' не знайдена.")
        return

    try:
        mods_dir.mkdir(parents=True, exist_ok=True)
    except OSError as e:
        print(f"❌ Помилка при створенні папки призначення: {e}")
        return

    try:
        mod_files = [f for f in source_dir.glob('*.jar')]
    except Exception as e:
        print(f"❌ Помилка при читанні папки-джерела: {e}")
        return

    if not mod_files:
        print("ℹ️ В папці 'mods+' немає .jar файлів для копіювання.")
        return

    print("\n📋 Копіювання файлів:")
    for mod_file in mod_files:
        try:
            destination_path = mods_dir / mod_file.name
            shutil.copy2(str(mod_file), str(destination_path))
            print(f"  ✅ {mod_file.name} -> {destination_path}")
        except Exception as e:
            print(f"  ❌ Помилка копіювання {mod_file.name}: {e}")

    print("\n✅ Синхронізацію модів завершено.")


if __name__ == "__main__":
    sync_mods()
