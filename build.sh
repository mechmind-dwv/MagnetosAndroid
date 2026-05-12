#!/bin/bash
# Script alternativo para compilar sin gradlew

echo "📦 Compilando Magnetos Android..."

# Verificar Java
if ! command -v javac &> /dev/null; then
    echo "❌ Java no encontrado. Instalando..."
    sudo apt install openjdk-17-jdk -y
fi

# Usar gradle directamente si está instalado
if command -v gradle &> /dev/null; then
    echo "✅ Usando gradle del sistema"
    gradle clean assembleDebug
else
    echo "❌ Gradle no encontrado. Instalando..."
    sudo apt install gradle -y
    gradle clean assembleDebug
fi

echo "✅ Build completado"
ls -la app/build/outputs/apk/debug/
