#!/bin/bash

# ----------------------------------------------------------------------
# Script interactivo para configurar:
#   1. Clave SSH para GitHub (usando el email proporcionado)
#   2. Autenticación con GitHub CLI (gh)
#   3. Repositorio remoto con URL SSH
# ----------------------------------------------------------------------

# Colores para mensajes interactivos
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función para imprimir mensajes con formato
print_msg() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[OK]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

# --- 1. Solicitar datos al usuario ---
echo "============================================="
echo "   Configuración Automática de GitHub"
echo "============================================="
echo ""

# Solicitar email
read -p "📧 Introduce tu correo de GitHub: " GITHUB_EMAIL

# Verificar que el email no esté vacío
if [ -z "$GITHUB_EMAIL" ]; then
    print_error "El correo no puede estar vacío. Saliendo..."
    exit 1
fi

# Solicitar usuario de GitHub
read -p "👤 Introduce tu usuario de GitHub: " GITHUB_USER

if [ -z "$GITHUB_USER" ]; then
    print_error "El usuario no puede estar vacío. Saliendo..."
    exit 1
fi

echo ""
print_msg "Configurando clave SSH para el email: $GITHUB_EMAIL"
print_msg "Conectando con el repositorio del usuario: $GITHUB_USER"
echo ""

# --- 2. Configurar clave SSH ---
print_msg "Paso 1/5: Verificando si ya existe una clave SSH..."
SSH_KEY_PATH="$HOME/.ssh/id_ed25519"

if [ -f "$SSH_KEY_PATH" ]; then
    print_warning "Ya existe una clave SSH en $SSH_KEY_PATH"
    read -p "¿Quieres generar una nueva clave? (sobrescribirá la anterior) [s/N]: " GENERATE_NEW
    if [[ ! "$GENERATE_NEW" =~ ^[sS]$ ]]; then
        print_msg "Usando la clave existente."
    else
        print_msg "Generando nueva clave SSH (sobrescribiendo)..."
        ssh-keygen -t ed25519 -C "$GITHUB_EMAIL" -f "$SSH_KEY_PATH" -N ""
        print_success "Nueva clave generada en $SSH_KEY_PATH"
    fi
else
    print_msg "Generando nueva clave SSH con algoritmo ed25519..."
    ssh-keygen -t ed25519 -C "$GITHUB_EMAIL" -f "$SSH_KEY_PATH" -N ""
    print_success "Clave generada en $SSH_KEY_PATH"
fi

# Asegurar permisos correctos
chmod 600 "$SSH_KEY_PATH"
chmod 644 "$SSH_KEY_PATH.pub"

# --- 3. Mostrar clave pública e instrucciones para agregarla a GitHub ---
echo ""
print_msg "📋 Tu CLAVE PÚBLICA SSH es:"
echo ""
cat "$SSH_KEY_PATH.pub"
echo ""
print_warning "Debes agregar esta clave a tu cuenta de GitHub."
echo "  1. Ve a: https://github.com/settings/ssh/new"
echo "  2. Título: 'MagnetosAndroid - $(hostname)'"
echo "  3. Pega la clave pública mostrada arriba."
echo "  4. Haz clic en 'Add SSH key'."
echo ""
read -p "✅ Presiona [Enter] cuando hayas agregado la clave en GitHub..."

# --- 4. Probar conexión SSH con GitHub ---
print_msg "Paso 2/5: Probando la conexión SSH con GitHub..."
ssh -T git@github.com -o StrictHostKeyChecking=accept-new 2>&1 | grep -q "successfully authenticated"
if [ $? -eq 0 ]; then
    print_success "✅ Conexión SSH exitosa."
else
    print_error "❌ La conexión SSH falló. Asegúrate de haber agregado la clave pública correctamente."
    read -p "Presiona [Enter] para continuar de todas formas..."
fi

# --- 5. Configurar GitHub CLI (gh) e iniciar sesión ---
print_msg "Paso 3/5: Verificando si GitHub CLI (gh) está instalado..."
if ! command -v gh &> /dev/null; then
    print_error "GitHub CLI no está instalado. Por favor, instálalo con:"
    echo "  curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg"
    echo "  echo 'deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main' | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null"
    echo "  sudo apt update && sudo apt install gh -y"
    exit 1
else
    print_success "GitHub CLI encontrado."
fi

print_msg "Iniciando sesión con GitHub CLI (modo SSH)..."
# --git-protocol ssh le dice a gh que use SSH para las operaciones git
# -p ssh -> usa SSH (detectará tus claves existentes)
gh auth login -p ssh --with-token <<< ""

if [ $? -ne 0 ]; then
    print_error "❌ Falló la autenticación con gh. Puedes intentarlo manualmente con: gh auth login"
    exit 1
else
    print_success "✅ Autenticación con gh completada."
fi

# --- 6. Configurar el repositorio remoto ---
print_msg "Paso 4/5: Configurando el repositorio remoto en SSH..."

# Detectar si estamos dentro de un repositorio git
if [ ! -d ".git" ]; then
    print_warning "No estás dentro de un repositorio Git."
    read -p "¿Quieres clonar el repositorio 'MagnetosAndroid' ahora? [s/N]: " CLONE_REPO
    if [[ "$CLONE_REPO" =~ ^[sS]$ ]]; then
        REPO_URL="git@github.com:$GITHUB_USER/MagnetosAndroid.git"
        print_msg "Clonando $REPO_URL ..."
        git clone "$REPO_URL"
        if [ $? -eq 0 ]; then
            cd "MagnetosAndroid"
            print_success "Repositorio clonado exitosamente."
        else
            print_error "Falló la clonación. Asegúrate de que el repositorio existe y tienes acceso."
            exit 1
        fi
    else
        print_warning "No se clonará el repositorio. Finalizando."
        exit 0
    fi
else
    print_msg "Actualizando URL remota a SSH (si es necesario)..."
    CURRENT_URL=$(git remote get-url origin 2>/dev/null)
    SSH_URL="git@github.com:$GITHUB_USER/MagnetosAndroid.git"
    
    if [[ "$CURRENT_URL" != "$SSH_URL" ]]; then
        git remote set-url origin "$SSH_URL"
        print_success "URL remota cambiada a: $SSH_URL"
    else
        print_success "La URL remota ya usa SSH."
    fi
fi

# --- 7. Verificación final ---
echo ""
print_msg "Paso 5/5: Verificaciones finales..."
echo "----------------------------------------"

# Verificar autenticación gh
gh auth status

# Verificar remoto
git remote -v

# (Opcional) Prueba de push
read -p "¿Quieres hacer una prueba de git push? (subirá un commit vacío) [s/N]: " TEST_PUSH
if [[ "$TEST_PUSH" =~ ^[sS]$ ]]; then
    echo " " >> README.md 2>/dev/null || echo "# MagnetosAndroid" > README.md
    git add README.md 2>/dev/null
    git commit -m "chore: prueba de configuración SSH" --allow-empty
    git push -u origin main
    if [ $? -eq 0 ]; then
        print_success "✅ Prueba de push exitosa. Todo está correcto."
    else
        print_error "❌ Falló el push. Revisa tu configuración remota y permisos."
    fi
fi

echo "----------------------------------------"
print_success "🎉 Configuración completada."
print_msg "Ahora puedes trabajar con tu repositorio usando SSH."
echo "============================================="
