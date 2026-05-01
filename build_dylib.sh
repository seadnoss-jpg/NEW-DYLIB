#!/bin/bash

echo "🔧 MERR ZIP DHE BËJE DYLIB"
echo "================================"

# Zbërtho zip
echo "1️⃣  Zbërthim ZIP..."
unzip -q bimasprj_with_keycheck.zip
ls -la bimasprj_modified/

# Shiko strukturën
echo ""
echo "2️⃣  Struktura e projektit:"
find bimasprj_modified -type f \( -name "*.h" -o -name "*.hpp" -o -name "*.cpp" -o -name "*.c" \) | head -20

# Shiko për Makefile
echo ""
echo "3️⃣  Kërkimi i Makefile-it..."
if [ -f "bimasprj_modified/Makefile" ]; then
    echo "✅ Makefile gjendet!"
    cd bimasprj_modified
    make clean 2>/dev/null || true
    make
    cd ..
elif [ -f "bimasprj_modified/CMakeLists.txt" ]; then
    echo "✅ CMakeLists.txt gjendet!"
    cd bimasprj_modified
    mkdir -p build
    cd build
    cmake ..
    make
    cd ../..
else
    echo "❌ Asnjë Makefile/CMake gjendet. Bëj manual..."
    
    # Merr të gjitha .cpp dhe .c files
    CPP_FILES=$(find bimasprj_modified -type f \( -name "*.cpp" -o -name "*.c" \) | grep -v "test\|Test" | tr '\n' ' ')
    
    if [ -z "$CPP_FILES" ]; then
        echo "❌ Asnjë source file gjendet!"
        exit 1
    fi
    
    echo "🔨 Kompajlim: $CPP_FILES"
    
    # Kompajlo dylib
    clang++ -fPIC -shared $CPP_FILES -o libbimas.dylib 2>&1
    
    if [ -f "libbimas.dylib" ]; then
        echo ""
        echo "✅ DYLIB KRIJUAR SUKSES!"
        ls -lh libbimas.dylib
        file libbimas.dylib
    else
        echo "❌ Gabim në kompajlim"
        exit 1
    fi
fi

echo ""
echo "✅ PËRFUNDUAR!"
find . -name "*.dylib" -type f 2>/dev/null | while read f; do
    echo "📦 $(du -h "$f" | cut -f1) - $f"
done
