#!/bin/bash
# ==========================================
# Autor: Instructor Sysadmin / Antigravity IDE
# Fecha: 2026-06-15
# Tema: Guía Docente - Condicionales (test, if/elif, case)
# Versión: 4.0
# Uso: Copiar y pegar cada bloque en la terminal. Usar las preguntas
#      predefinidas ANTES de ejecutar el código para fomentar la deducción.
# ==========================================

# ---------------------------------------------------------
# DEMO 1: EL SECRETO DE LOS CORCHETES (EL COMANDO 'TEST')
# ---------------------------------------------------------

# OBJETIVO: Desmitificar que los corchetes `[ ]` en Bash no son sintaxis especial, sino un comando real llamado `test`.
# ESPERADO: Ambos comandos (test y corchetes) no mostrarán salida, pero al leer el Exit Status ($?), arrojarán '0' (Verdadero).
# PREGUNTA: "En casi todos los lenguajes de programación usamos 'if (condición)'. En Bash usamos 'if [ condición ]'. ¿Sabían que ese corchete '[' es literalmente un programa ejecutable en Linux?"
test "$USER" = "root" || echo "No eres root (Exit: $?)"
[ "$USER" = "root" ] || echo "Sigo sin ser root (Exit: $?)"


# ---------------------------------------------------------
# DEMO 2: EVALUANDO STRINGS Y VARIABLES VACÍAS (-z / -n)
# ---------------------------------------------------------

# OBJETIVO: Demostrar cómo verificar si una variable tiene contenido (-n) o está vacía (-z de Zero).
# ESPERADO: Como borramos la variable, el test '-z' dará verdadero y lanzará el mensaje de error.
# TIP DOCENTE: Ejecute el bloque completo. Explique que esto reemplaza la mala práctica de hacer `[ "$VAR" = "" ]`.
# PREGUNTA: "Si un usuario presiona Enter sin escribir su contraseña, ¿cómo detectamos que la cadena de texto mide literalmente CERO bytes de longitud?"
unset MI_VARIABLE
[ -z "$MI_VARIABLE" ] && echo "ERROR: La variable está vacía (Zero length)."


# ---------------------------------------------------------
# DEMO 3: EVALUANDO ENTEROS Y ARGUMENTOS (-gt, -eq)
# ---------------------------------------------------------

# OBJETIVO: Comprobar la cantidad exacta de argumentos recibidos usando operadores matemáticos de Bash (-ne: Not Equal, -eq: Equal).
# ESPERADO: Cargamos 2 parámetros, pero exigimos 3. El script detectará la falta y arrojará el error.
# PREGUNTA: "Si nuestro script requiere estrictamente [Archivo_Origen], [Archivo_Destino] y [Nivel_Compresión]... ¿Cómo evitamos que arranque si el usuario solo le pasa 2 parámetros?"
set -- "origen.txt" "destino.txt"

if [ $# -ne 3 ]; then
    echo "Uso incorrecto: Esperaba 3 argumentos, pero recibí $#."
else
    echo "Iniciando proceso..."
fi


# ---------------------------------------------------------
# DEMO 4: EVALUANDO ARCHIVOS Y DIRECTORIOS (-d, -f, -x)
# ---------------------------------------------------------

# OBJETIVO: Verificar el tipo y permisos de un archivo en el sistema de ficheros antes de interactuar con él.
# ESPERADO: Confirmará que /etc es un Directorio (-d) y no un Archivo regular (-f).
# TIP DOCENTE: Mencione la regla del 80/20 del libro: "20% del código es el script, 80% es manejar errores y eventualidades (como que el archivo no exista)".
# PREGUNTA: "Antes de hacer un 'rm' o un 'cp' a una ruta, ¿qué le deberíamos preguntar al sistema operativo para no destruir nuestro servidor por accidente?"
RUTA="/etc"

if [ -d "$RUTA" ]; then
    echo "Todo bien: '$RUTA' es un Directorio existente."
elif [ -f "$RUTA" ]; then
    echo "Cuidado: '$RUTA' es un Archivo regular."
else
    echo "La ruta no existe."
fi


# ---------------------------------------------------------
# DEMO 5: LA ELEGANCIA DE 'CASE' (PATTERN MATCHING)
# ---------------------------------------------------------

# OBJETIVO: Reemplazar múltiples "elif" con la estructura "case", usando rangos y comodines (*).
# ESPERADO: Al inyectar una 'B' mayúscula, hará match con el primer patrón [A-C].
# PREGUNTA: "Si un menú interactivo tiene 10 opciones distintas, hacer 10 'elif' seguidos es una pesadilla de leer. ¿Qué estructura existe para hacer 'match' directo contra una lista de opciones?"
set -- "B"

case $1 in
    [A-C]|[a-c]) 
        echo "Opción detectada: Compresión ALTA o Media."
        ;;
    [dD]) 
        echo "Opción detectada: Compresión BAJA."
        ;;
    *) 
        echo "Opción '$1' no válida. Abortando."
        ;;
esac