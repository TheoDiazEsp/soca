#!/bin/bash
# ==========================================
# Autor: Instructor Sysadmin / Antigravity IDE
# Fecha: 2026-06-15
# Tema: Guía Docente - Sintaxis Alternativa y Avanzada ([[ ]], (( )), Defaults)
# Versión: 6.0
# Uso: Copiar y pegar cada bloque en la terminal. Usar las preguntas
#      predefinidas ANTES de ejecutar el código para fomentar la deducción.
# ==========================================

# ---------------------------------------------------------
# DEMO 1: EL HUNDIMIENTO DEL TITANIC (EL PELIGRO DE LOS ESPACIOS)
# ---------------------------------------------------------

# 🎯 OBJETIVO: Demostrar por qué expandir variables sin comillas dobles rompe los scripts cuando hay espacios.
# ✅ ESPERADO: El primer 'test' fallará con "too many arguments" porque Bash ve 3 palabras. El segundo funcionará.
# ❓ PREGUNTA A LA CLASE: "Si guardamos el nombre de un archivo llamado 'mi archivo.txt' en una variable y evaluamos si existe con [ -f $ARCHIVO ]... ¿Qué creen que entenderá Bash internamente?"
ARCHIVO="mi archivo.txt"

# Esto fallará estrepitosamente:
[ -f $ARCHIVO ] 

# Esto salvará nuestro código:
[ -f "$ARCHIVO" ] && echo "Archivo evaluado correctamente."


# ---------------------------------------------------------
# DEMO 2: LA EVOLUCIÓN: CORCHETES DOBLES [[ ]]
# ---------------------------------------------------------

# 🎯 OBJETIVO: Introducir '[[ ]]' como una palabra clave nativa de Bash que es inmune a la ruptura por espacios.
# ✅ ESPERADO: No mostrará error de sintaxis, incluso sin usar comillas en la variable.
# 🗣️ TIP DOCENTE: Explique que '[' es un comando viejo y tonto, mientras que '[[' es una estructura de Bash moderna e inteligente que "ve" la variable completa.
# ❓ PREGUNTA A LA CLASE: "Si se olvidan de poner comillas en un script gigante, todo explota. ¿Qué sintaxis moderna introdujo Bash para perdonarnos este error humano?"
[[ -f $ARCHIVO ]] || echo "Evaluación exitosa. ¡No necesité comillas!"


# ---------------------------------------------------------
# DEMO 3: EXPRESIONES REGULARES NATIVAS (=~)
# ---------------------------------------------------------

# 🎯 OBJETIVO: Usar el operador '=~' dentro de '[[ ]]' para validar patrones de texto sin usar utilidades externas como grep.
# ✅ ESPERADO: Detectará correctamente que el archivo tiene la extensión '.pl'.
# ❓ PREGUNTA A LA CLASE: "Si queremos verificar que el archivo que subió un usuario termina exactamente en '.pl' (Perl), ¿cómo lo validamos nativamente sin invocar programas externos?"
SCRIPT="herramienta.pl"

if [[ $SCRIPT =~ \.pl$ ]]; then
    echo "✅ Archivo Perl detectado mediante Regex."
fi


# ---------------------------------------------------------
# DEMO 4: VALORES POR DEFECTO (PARAMETER SUBSTITUTION)
# ---------------------------------------------------------

# 🎯 OBJETIVO: Asignar un valor predeterminado (fallback) en una sola línea si una variable está vacía o no existe.
# ✅ ESPERADO: Como $1 está vacío en la terminal, asignará 'Anonymous' a la variable NOMBRE.
# 🗣️ TIP DOCENTE: Ejecute esto e invite a los alumnos a usar la notación ':-' en lugar de hacer bloques enteros de 'if [ -z $VAR ]'.
# ❓ PREGUNTA A LA CLASE: "Si nuestro script requiere un nombre de usuario por argumento ($1) pero el operador olvida pasarlo, ¿cómo le asignamos 'Invitado' por defecto usando una sola línea de código?"
unset 1
NOMBRE=${1:-"Anonymous"}
echo "Bienvenido al sistema, $NOMBRE"


# ---------------------------------------------------------
# DEMO 5: MATEMÁTICA ESTILO 'C' CON DOBLE PARÉNTESIS (( ))
# ---------------------------------------------------------

# 🎯 OBJETIVO: Realizar aritmética y evaluaciones lógicas modernas usando '(( ))'.
# ✅ ESPERADO: Imprimirá '2', y luego evaluará matemáticamente usando el símbolo '>' estándar.
# 🗣️ TIP DOCENTE: Destacar fuertemente que *dentro* de '(( ))' las variables no necesitan el símbolo '$'. Esto limpia muchísimo la sintaxis.
# ❓ PREGUNTA A LA CLASE: "En el capítulo anterior usamos '-gt' para decir 'Mayor que'. Si los programadores de todo el mundo usan '>', ¿por qué nosotros no? ¿Qué sintaxis nos permite escribir matemática natural?"
CONTADOR=1

# Incremento C-Style
(( CONTADOR++ ))
echo "El contador subió a: $CONTADOR"

# Evaluación matemática estándar
if (( CONTADOR > 1 )); then
    echo "¡La matemática moderna en Bash funciona!"
fi