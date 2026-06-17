#!/bin/bash
# ==========================================
# Autor: Instructor Sysadmin / Antigravity IDE
# Fecha: 2026-06-15
# Tema: Guía Docente - Procesamiento de Datos con AWK (Columnas, Filtros, Printf)
# Versión: 11.0
# Uso: Copiar y pegar cada bloque en la terminal. Usar las preguntas
#      predefinidas ANTES de ejecutar el código para fomentar la deducción.
# ==========================================

# ---------------------------------------------------------
# SETUP INICIAL: CREACIÓN DE BASE DE DATOS SIMULADA
# ---------------------------------------------------------
# Creamos un archivo passwd falso para que la clase sea 100% predecible.
echo -e "root:x:0:0:root:/root:/bin/bash\ndaemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin\nbin:x:2:2:bin:/bin:/usr/sbin/nologin\nusuario:x:1000:1000:usuario:/home/usuario:/bin/bash\ninvitado:x:1001:1001:invitado:/home/invitado:/bin/bash" > passwd_demo.txt


# ---------------------------------------------------------
# DEMO 1: EXTRACCIÓN BÁSICA DE COLUMNAS ($1, $3)
# ---------------------------------------------------------

# 🎯 OBJETIVO: Enseñar cómo awk divide cada línea en campos (fields) usando un delimitador.
# ✅ ESPERADO: Mostrará únicamente el nombre de usuario (Columna 1) y su UID (Columna 3).
# ❓ PREGUNTA A LA CLASE: "Ayer vimos que 'grep' filtra filas completas. Pero si el jefe pide 'Solo quiero los nombres de usuario y sus UIDs de este archivo', grep no nos sirve porque trae toda la línea. ¿Qué herramienta puede leer verticalmente por columnas?"
echo "--- Extracción de Columnas 1 y 3 ---"
awk -F":" '{ print $1, $3 }' passwd_demo.txt


# ---------------------------------------------------------
# DEMO 2: EL CICLO DE VIDA DE AWK (BEGIN y END)
# ---------------------------------------------------------

# 🎯 OBJETIVO: Entender que awk evalúa 'BEGIN' antes de abrir el archivo, y 'END' tras cerrarlo.
# ✅ ESPERADO: Imprimirá un encabezado, procesará los usuarios, y finalmente mostrará un pie de página.
# 🗣️ TIP DOCENTE: Explique que el bloque principal `{ print $1 }` se repite una vez *por cada línea* del archivo, mientras que BEGIN y END se ejecutan estrictamente una sola vez.
# ❓ PREGUNTA A LA CLASE: "Si awk ejecuta la acción principal por cada línea del archivo, ¿cómo le decimos que imprima un título 'REPORTE' solo al principio, y no 50 veces entre cada línea?"
awk -F":" '
BEGIN { print "=== REPORTE DE USUARIOS ===" }
{ print "- " $1 }
END { print "=== FIN DEL REPORTE ===" }
' passwd_demo.txt


# ---------------------------------------------------------
# DEMO 3: FILTRADO MATEMÁTICO AVANZADO
# ---------------------------------------------------------

# 🎯 OBJETIVO: Usar awk para evaluar condiciones matemáticas sin recurrir a 'grep' o bucles 'if'.
# ✅ ESPERADO: Mostrará únicamente a 'usuario' e 'invitado', ya que en Linux los usuarios reales suelen tener un UID >= 1000.
# 🗣️ TIP DOCENTE: Este es el "killer feature" de awk frente a herramientas como 'cut'. 'cut' puede extraer columnas, pero no puede evaluar si un número es mayor que otro. Awk sí.
# ❓ PREGUNTA A LA CLASE: "Queremos extraer solo a los usuarios humanos (no del sistema). Sabemos que en Linux su ID (columna 3) es mayor a 999. ¿Grep puede hacer matemáticas para saber si un número es mayor a 999? ¡No, pero awk sí!"
echo -e "\n--- Filtrando Usuarios Regulares (UID > 999) ---"
awk -F":" '$3 > 999 { print "Usuario Humano:", $1, "-> UID:", $3 }' passwd_demo.txt


# ---------------------------------------------------------
# DEMO 4: VARIABLES INTERNAS MAGICAS (NR)
# ---------------------------------------------------------

# 🎯 OBJETIVO: Utilizar la variable NR (Number of Records) para enumerar líneas y limitar salidas.
# ✅ ESPERADO: Numerará las salidas y se detendrá exactamente en la línea 3.
# ❓ PREGUNTA A LA CLASE: "Tenemos un archivo de 2 millones de líneas. Solo queremos imprimir de la línea 1 a la 3 para ver cómo es la estructura, y además ponerles un número al lado. ¿Tiene awk una variable interna que recuerde en qué línea va?"
echo -e "\n--- Primeras 3 líneas numeradas ---"
awk -F":" 'NR <= 3 { print NR ")", $1, "usa el shell:", $7 }' passwd_demo.txt


# ---------------------------------------------------------
# DEMO 5: FORMATEO PERFECTO CON PRINTF
# ---------------------------------------------------------

# 🎯 OBJETIVO: Reemplazar el desordenado 'print' con 'printf' (Print Format) para alinear tablas como en C.
# ✅ ESPERADO: Las columnas se alinearán perfectamente en pantalla, rellenando con espacios blancos dinámicamente.
# 🗣️ TIP DOCENTE: Desglose el '%-10s': '%' inicia el formato, '-' alinea a la izquierda, '10' reserva 10 espacios, 's' es de String. El '\n' es vital porque a diferencia de 'print', 'printf' no salta de línea por defecto.
# ❓ PREGUNTA A LA CLASE: "Si usamos la coma (,) en awk, simplemente pone un espacio. Si los nombres tienen distintas longitudes, la tabla se verá chueca. ¿Cómo tomamos prestado de lenguajes como C o C++ para crear tablas perfectas en la terminal?"
echo -e "\n--- Tabla Formateada ---"
awk -F":" '
BEGIN { 
    printf "%-10s | %-5s | %s\n", "USUARIO", "UID", "SHELL" 
    print "--------------------------------------" 
} 
{ 
    printf "%-10s | %-5s | %s\n", $1, $3, $7 
}' passwd_demo.txt


# ---------------------------------------------------------
# DEMO 6: SCRIPTS DE AWK EXTERNOS (CONTROL FILES)
# ---------------------------------------------------------

# 🎯 OBJETIVO: Extraer el código complejo de awk hacia su propio archivo para mantener limpio el script principal de Bash.
# ✅ ESPERADO: Generará un archivo 'reporte.awk' y lo ejecutará pasándole el archivo de datos con la bandera '-f' (file).
# ❓ PREGUNTA A LA CLASE: "El comando de arriba ya ocupa 8 líneas. En un script de Bash gigante esto es ilegible. Si awk es un lenguaje de programación, ¿podemos guardar su código en su propio archivo '.awk' e invocarlo desde Bash?"

# Guardamos el código AWK en un archivo dedicado
cat << 'EOF' > reporte.awk
BEGIN { 
    FS=":"
    printf "%-10s %-5s\n", "NOMBRE", "ID"
    print "================"
}
$3 > 999 {
    printf "%-10s %-5s\n", $1, $3
}
END {
    print "================"
    print "Total procesado:", NR, "líneas."
}
EOF

echo -e "\n--- Ejecutando archivo AWK externo (-f) ---"
awk -f reporte.awk passwd_demo.txt