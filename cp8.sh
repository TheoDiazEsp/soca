#!/bin/bash
# ==========================================
# Autor: Instructor Sysadmin / Antigravity IDE
# Fecha: 2026-06-15
# Tema: Guía Docente - Filtrado Avanzado (grep, Regex) y Edición (sed)
# Versión: 9.0
# Uso: Copiar y pegar cada bloque en la terminal. Usar las preguntas
#      predefinidas ANTES de ejecutar el código para fomentar la deducción.
# ==========================================

# --- SETUP INICIAL PARA LA DEMOSTRACIÓN ---
# Creamos archivos de prueba locales para no alterar el sistema real.
echo -e "root:x:0:0:root:/root:/bin/bash\nuser:x:1000:1000:user:/home/user:/bin/bash\ndaemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin" > passwd_demo.txt
echo -e "color\ncolour\nqueueing\nplatypus" > words_demo.txt


# ---------------------------------------------------------
# DEMO 1: GREP (BÚSQUEDA) Y CONTEO RÁPIDO (-c)
# ---------------------------------------------------------

# 🎯 OBJETIVO: Extraer información específica y contar coincidencias sin imprimir todo el texto.
# ✅ ESPERADO: El primer comando mostrará 2 líneas completas. El segundo solo mostrará el número '2'.
# ❓ PREGUNTA A LA CLASE: "Tenemos un archivo de logs con 1 millón de líneas. Si el jefe nos pregunta '¿Cuántos errores críticos hubo hoy?', ¿vamos a imprimir todas las líneas y contarlas a mano en la pantalla?"
echo "--- Usuarios con acceso a Bash ---"
grep "/bin/bash" passwd_demo.txt

echo -n "Total de usuarios con Bash: "
grep -c "/bin/bash" passwd_demo.txt


# ---------------------------------------------------------
# DEMO 2: EXPRESIONES REGULARES (REGEX) CON GREP -E
# ---------------------------------------------------------

# 🎯 OBJETIVO: Usar Regex para flexibilizar las búsquedas (caracteres opcionales '?' y multiplicadores '{}').
# ✅ ESPERADO: El primer comando encontrará tanto "color" (US) como "colour" (UK). El segundo encontrará "queueing" (4 vocales seguidas).
# 🗣️ TIP DOCENTE: Recuerde a los alumnos que la bandera '-E' (Extended) es necesaria para usar operadores avanzados como '?' o '{}' sin tener que escaparlos con '\'.
# ❓ PREGUNTA A LA CLASE: "Si estamos buscando la palabra 'color' en un archivo, pero sabemos que el programador británico a veces escribe 'colour' con 'u'... ¿Cómo buscamos ambas variaciones con un solo comando?"

echo -e "\n--- Búsqueda Regex: Carácter opcional (?) ---"
grep -E 'colou?r' words_demo.txt

echo -e "\n--- Búsqueda Regex: Multiplicadores ({4}) ---"
grep -E '[aeiou]{4}' words_demo.txt


# ---------------------------------------------------------
# DEMO 3: INTRODUCCIÓN A SED (SUSTITUCIÓN DE TEXTO)
# ---------------------------------------------------------

# 🎯 OBJETIVO: Reemplazar texto en un flujo de datos (Stream) sin alterar el archivo original.
# ✅ ESPERADO: Imprimirá en pantalla el archivo, pero donde decía 'bash', ahora dirá 'zsh'. El archivo passwd_demo.txt original seguirá intacto.
# ❓ PREGUNTA A LA CLASE: "El comando 'grep' nos permite VER datos. Pero, ¿qué herramienta usamos si queremos LEER un archivo, CAMBIAR una palabra al vuelo y MOSTRAR el resultado, todo en una fracción de segundo?"
echo -e "\n--- Sustitución con sed (s/viejo/nuevo/) ---"
sed 's/bash/zsh/' passwd_demo.txt


# ---------------------------------------------------------
# DEMO 4: EL PROBLEMA DE LAS RUTAS (DELIMITADORES PERSONALIZADOS)
# ---------------------------------------------------------

# 🎯 OBJETIVO: Demostrar cómo cambiar el delimitador de sed (de '/' a '@') para evitar el "Síndrome del Palillo" (Leaning Toothpick Syndrome).
# ✅ ESPERADO: Reemplazará exactamente la ruta absoluta /bin/bash por /usr/bin/zsh de forma legible.
# 🗣️ TIP DOCENTE: Muestre cómo se vería con slashes normales: `sed 's/\/bin\/bash/\/usr\/bin\/zsh/'`. Es ilegible. Explicar que sed permite usar cualquier carácter (como '@' o '#') como delimitador es un "mind-blow" para los estudiantes.
# ❓ PREGUNTA A LA CLASE: "Si la sintaxis de sed es 's/viejo/nuevo/', ¿qué pasa si la palabra vieja es una ruta de Linux como '/bin/bash'? ¡Los slashes chocarán y sed se romperá! ¿Tenemos que escapar todo con diagonales invertidas o hay un truco mejor?"
echo -e "\n--- Uso de delimitadores personalizados (@) en sed ---"
sed 's@/bin/bash@/usr/bin/zsh@' passwd_demo.txt


# ---------------------------------------------------------
# DEMO 5: EDICIÓN IN-PLACE CON RED DE SEGURIDAD (-i.bak)
# ---------------------------------------------------------

# 🎯 OBJETIVO: Modificar el archivo permanentemente en el disco, pero creando una copia de seguridad automática.
# ✅ ESPERADO: El comando no mostrará salida. El archivo passwd_demo.txt se habrá modificado, y aparecerá un nuevo archivo llamado passwd_demo.txt.bak con la versión antigua.
# ❓ PREGUNTA A LA CLASE: "Si usamos 'sed -i' para editar permanentemente un archivo de configuración crítico y nos equivocamos en el Regex... destruimos el servidor. ¿Cómo le decimos a sed que edite el archivo pero nos guarde un salvavidas automáticamente?"
echo -e "\n--- Aplicando cambios con backup (-i.bak) ---"
sed -i.bak 's@/bin/bash@/usr/bin/zsh@' passwd_demo.txt

echo "Revisando archivos generados:"
ls -l passwd_demo.txt*

echo -e "\nContenido actual (modificado):"
cat passwd_demo.txt