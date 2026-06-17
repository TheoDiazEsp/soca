#!/bin/bash
# ==========================================
# Autor: Instructor Sysadmin / Antigravity IDE
# Fecha: 2026-06-15
# Tema: Guía Docente - AWK Avanzado (Filtros Negativos, NF, RS para XML)
# Versión: 13.0
# Uso: Copiar y pegar cada bloque en la terminal. Usar las preguntas
#      predefinidas ANTES de ejecutar el código para fomentar la deducción.
# ==========================================

# ---------------------------------------------------------
# SETUP INICIAL: CREACIÓN DE MOCK DATA
# ---------------------------------------------------------
# Simulamos la salida del comando 'lastlog' y un archivo XML para la clase.
cat << 'EOF' > lastlog_demo.txt
Username         Port     From             Latest
root             pts/0    192.168.1.10     Tue Oct 20 10:00:00 +0100 2015
daemon                                     **Never logged in**
bob              tty1                      Thu Oct 22 13:34:48 +0100 2015
tux              pts/1    192.168.0.3      Thu Oct 22 13:31:04 +0100 2015
EOF

cat << 'EOF' > catalog_demo.xml
<product>
<name>drill</name>
<price>99</price>
<stock>5</stock>
</product>

<product>
<name>hammer</name>
<price>10</price>
<stock>50</stock>
</product>
EOF


# ---------------------------------------------------------
# DEMO 1: FILTRADO HORIZONTAL NEGATIVO Y CONTADORES
# ---------------------------------------------------------

# 🎯 OBJETIVO: Usar el operador lógico NOT (!) para excluir líneas basura y contar los resultados.
# ✅ ESPERADO: Imprimirá solo las filas de 'bob' y 'tux' (ignorando encabezados, 'root' y los que nunca se loguearon), y mostrará el total (2).
# 🗣️ TIP DOCENTE: Explique que el bloque principal de AWK puede tener condiciones previas. Solo si la condición es Verdadera, ejecuta lo que está entre llaves {}.
# ❓ PREGUNTA A LA CLASE: "El comando lastlog nos muestra cientos de usuarios del sistema que dicen '**Never logged in**' o 'root'. Si queremos auditar SOLO a los humanos reales, ¿cómo le decimos a AWK 'Procesa esta línea, pero SOLO SI NO contiene X, Y ni Z'?"
echo "--- Usuarios Reales Logueados ---"
awk '!/Never logged in/ && !/^Username/ && !/^root/ { 
    cnt++ 
    print $0 
} 
END { 
    print "Total de Usuarios Procesados:", cnt 
}' lastlog_demo.txt


# ---------------------------------------------------------
# DEMO 2: LÓGICA BASADA EN CANTIDAD DE COLUMNAS (NF)
# ---------------------------------------------------------

# 🎯 OBJETIVO: Utilizar la variable interna NF (Number of Fields) para adaptar la lectura cuando los datos son asimétricos.
# ✅ ESPERADO: Parseará a 'bob' (login local, 8 columnas) y a 'tux' (login remoto, 9 columnas) extrayendo las fechas correctamente sin mezclar los datos.
# ❓ PREGUNTA A LA CLASE: "Miren el archivo lastlog. 'bob' se conectó localmente y tiene 8 columnas. 'tux' se conectó remoto y tiene su IP, desplazando la fecha a la columna 9. Si imprimimos \$4, en uno saldrá el mes y en otro la IP. ¿Tiene AWK alguna forma mágica de saber cuántas columnas tiene la fila actual para aplicar un 'if'?"
echo -e "\n--- Parseo Adaptativo por NF ---"
awk '!/Never logged in/ && !/^Username/ && !/^root/ { 
    if (NF == 8) {
        printf "Local  -> %-8s | Fecha: %s %s %s\n", $1, $4, $5, $8
    } else {
        printf "Remoto -> %-8s | Fecha: %s %s %s | IP: %s\n", $1, $5, $6, $9, $3
    }
}' lastlog_demo.txt


# ---------------------------------------------------------
# DEMO 3: MAGIA OSCURA: RECORD SEPARATOR (RS) Y XML
# ---------------------------------------------------------

# 🎯 OBJETIVO: Procesar archivos en bloques multilinea alterando el Record Separator (RS).
# ✅ ESPERADO: En lugar de procesar línea por línea, AWK procesará un bloque XML completo de "<product> a </product>" como si fuera una sola fila.
# 🗣️ TIP DOCENTE: Este es el concepto más poderoso del capítulo. Al hacer RS="\n\n", le decimos a AWK que el salto de línea simple ya no es el fin del registro, sino que los registros están separados por líneas en blanco.
# ❓ PREGUNTA A LA CLASE: "Hasta hoy, las herramientas de Linux leen 'línea por línea'. Pero un archivo XML o un VirtualHost tiene un solo dato dividido en 5 líneas. ¿Cómo 'hackeamos' la forma en que AWK lee los archivos para que consuma párrafos enteros en lugar de renglones?"
echo -e "\n--- Procesamiento de Bloques XML ---"
awk '
BEGIN { 
    RS="\n\n"   # El registro termina con doble salto de línea
} 
/hammer/ { 
    print "Bloque detectado:\n" $0 
}' catalog_demo.xml


# ---------------------------------------------------------
# DEMO 4: DECONSTRUYENDO ETIQUETAS (FS DINÁMICO)
# ---------------------------------------------------------

# 🎯 OBJETIVO: Parsear los valores dentro del XML usando corchetes angulares como Field Separators (FS).
# ✅ ESPERADO: Buscará dinámicamente "drill" y extraerá limpiamente el Precio y el Stock sin las etiquetas XML.
# 🗣️ TIP DOCENTE: Muestre cómo '<price>99</price>' se convierte en columnas si el delimitador es '<' o '>'. La columna 1 es vacía, la 2 es 'price', la 3 es '99', la 4 es '/price'.
# ❓ PREGUNTA A LA CLASE: "Ya tenemos el bloque XML de 'drill'. Pero los datos están sucios con '<name>' y '</price>'. Si en el capítulo 10 vimos que FS=':' separaba contraseñas, ¿qué pasa si le decimos a AWK que el delimitador de columnas son los símbolos < y >?"
echo -e "\n--- Extracción Limpia de XML ---"
awk -v busqueda="drill" '
BEGIN { 
    RS="\n\n"       # Separa por bloques (párrafos)
    FS="[><]"       # Separa las columnas por < o >
    OFS=""          # Output Field Separator (sin espacios extra)
} 
$0 ~ busqueda { 
    print "Producto: ", $5
    print "Precio: $", $9
    print "Stock: ", $13
}' catalog_demo.xml