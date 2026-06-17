#!/bin/bash
# ==========================================
# Autor: Instructor Sysadmin / Antigravity IDE
# Fecha: 2026-06-15
# Tema: Guía Docente - Modularidad con Funciones y Retorno de Valores
# Versión: 8.0
# Uso: Copiar y pegar cada bloque en la terminal. Usar las preguntas
#      predefinidas ANTES de ejecutar el código para fomentar la deducción.
# ==========================================

# ---------------------------------------------------------
# DEMO 1: DECLARACIÓN Y MEMORIA DE FUNCIONES
# ---------------------------------------------------------

# OBJETIVO: Crear una función básica y demostrar cómo Bash la almacena en memoria como si fuera un comando nativo.
# ESPERADO: Ejecutará la función mostrando el uptime, y luego 'type' confirmará que es una función, mostrando su código fuente.
# PREGUNTA: "Si tenemos un bloque de código de 20 líneas que revisa la salud del servidor y necesitamos usarlo en 5 partes distintas del script, ¿vamos a copiar y pegar esas 20 líneas 5 veces? ¿Qué pasa si luego hay que arreglar un bug en ese bloque?"

# Declaración
function show_system {
    echo "=== Diagnóstico Rápido ==="
    uptime
}

# Invocación
show_system

# Inspección de memoria
type show_system


# ---------------------------------------------------------
# DEMO 2: PARÁMETROS INTERNOS DE UNA FUNCIÓN
# ---------------------------------------------------------

# OBJETIVO: Demostrar que las funciones tienen su propio ecosistema de argumentos posicionales ($1, $2), independientes del script principal.
# ESPERADO: La función tomará "servidor.log" como $1 y simulará una limpieza (el PDF usa sed para borrar comentarios y líneas vacías).
# TIP DOCENTE: Recalque que invocar una función en Bash es exactamente igual que invocar un comando de Linux: se pasan argumentos separados por espacios, NO entre paréntesis como en Python/JS.
# PREGUNTA: "En Python llamamos a las funciones así: 'limpiar(archivo)'. Si en Bash las funciones se comportan como comandos independientes, ¿cómo creen que le pasamos el nombre del archivo?"

function clean_file {
    echo "Iniciando purga de comentarios y líneas vacías en: $1"
    # El código real de sed sería: sed -i.bak '/^\s*#/d;/^$/d' "$1"
    echo "Archivo $1 limpiado exitosamente."
}

# Ejecución pasando un parámetro
clean_file "/var/log/servidor.log"


# ---------------------------------------------------------
# DEMO 3: EL MITO DEL 'RETURN' EN BASH (COMMAND SUBSTITUTION)
# ---------------------------------------------------------

# OBJETIVO: Explicar que la palabra clave 'return' en Bash solo devuelve códigos numéricos de estado (0-255), NO texto. Para retornar texto, usamos 'echo' y '$()'.
# ESPERADO: Convertirá "HOLA CLASE" a minúsculas usando 'tr' y guardará el resultado en una variable.
# TIP DOCENTE: Ejecute esto y explique el uso del Here-String ('<<<'). Es mucho más eficiente que hacer un 'echo $1 | tr ...' porque no crea un subproceso (pipe).
# PREGUNTA: "Si en Bash el comando 'return' solo sirve para decir si hubo error (Exit Status), ¿cómo extraemos una cadena de texto procesada desde el interior de una función hacia nuestro script principal?"

function to_lower {
    # Convertimos a minúscula y lo imprimimos (esto es nuestro "return")
    tr '[A-Z]' '[a-z]' <<< "$1"
}

# Capturamos la impresión de la función usando $()
INPUT_USUARIO="HOLA CLASE"
TEXTO_LIMPIO=$(to_lower "$INPUT_USUARIO")

echo "El texto procesado es: $TEXTO_LIMPIO"


# ---------------------------------------------------------
# DEMO 4: REFACTORIZANDO MENÚS (CÓDIGO LIMPIO)
# ---------------------------------------------------------

# OBJETIVO: Usar funciones para mantener la estructura de control (case) extremadamente limpia y fácil de leer.
# ESPERADO: Un case minimalista donde cada opción invoca a una función dedicada, en lugar de estar saturado de lógica.
# PREGUNTA: "Miren este bloque 'case'. Si el proceso de 'Backup' tuviera 100 líneas de código, ¿dónde sería mejor poner esas 100 líneas: mezcladas dentro del 'case' o escondidas dentro de la función 'do_backup'?"

# Definimos los "Building Blocks"
function do_backup {
    echo "Comprimiendo archivos..."
    # tar -czvf backup.tgz /home/user
}

function show_calendar {
    echo "Desplegando calendario..."
    cal
}

# Simulamos la elección del usuario (Convertida a minúscula para evitar errores de CapsLock)
OPCION_CRUDA="B"
OPCION=$(to_lower "$OPCION_CRUDA")

case "$OPCION" in
    a) 
        do_backup 
        ;;
    b) 
        show_calendar 
        ;;
    c) 
        echo "Saliendo..." 
        ;;
    *) 
        echo "Opción inválida." 
        ;;
esac