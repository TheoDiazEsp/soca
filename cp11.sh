#!/bin/bash
# ==========================================
# Autor: Instructor Sysadmin / Antigravity IDE
# Fecha: 2026-06-15
# Tema: Guía Docente - Análisis de Logs Reales con AWK (Arreglos y Reportes)
# Versión: 12.0
# Uso: Copiar y pegar cada bloque en la terminal. Usar las preguntas
#      predefinidas ANTES de ejecutar el código para fomentar la deducción.
# ==========================================

# ---------------------------------------------------------
# SETUP INICIAL: CREACIÓN DE LOGS SIMULADOS (MOCK DATA)
# ---------------------------------------------------------
# Simulamos un 'access.log' de Apache (Formato Combinado) y un log de Postfix
cat << 'EOF' > apache_demo.log
127.0.0.1 - - [12/Oct/2015:09:48:42 +0000] "GET / HTTP/1.1" 200 3525
127.0.0.1 - - [12/Oct/2015:09:48:43 +0000] "GET /favicon.ico HTTP/1.1" 404 3689
192.168.1.5 - - [12/Oct/2015:09:48:45 +0000] "GET /wp-admin HTTP/1.1" 403 500
192.168.1.5 - - [12/Oct/2015:09:48:46 +0000] "GET /login HTTP/1.1" 200 1500
192.168.1.5 - - [12/Oct/2015:09:48:47 +0000] "GET /dashboard HTTP/1.1" 200 2500
203.0.113.8 - - [13/Oct/2015:10:00:00 +0000] "GET /index.html HTTP/1.1" 200 1024
EOF

cat << 'EOF' > mail_demo.log
Oct 12 17:00:47 server postfix/local[10109]: 80346680EB: to=<root@server>, relay=local, status=sent
Oct 12 17:05:00 server postfix/local[10110]: 80346680EC: from=<admin@server>, relay=local, status=sent
EOF


# ---------------------------------------------------------
# DEMO 1: FILTRADO CON OPERADOR DE COINCIDENCIA (~)
# ---------------------------------------------------------

# OBJETIVO: Usar el operador `~` (match) para aplicar una Expresión Regular SOLO a una columna específica.
# ESPERADO: Mostrará únicamente las peticiones realizadas el "12/Oct/2015".
# TIP DOCENTE: Recuerde a la clase que en el log de Apache, `$1` es la IP, `$4` es la Fecha y `$9` es el Código de Estado HTTP.
# PREGUNTA: "Si usamos 'grep 12/Oct', buscará en toda la línea. ¿Qué pasa si un archivo se llama '12/Oct.jpg'? Grep se confundiría. ¿Cómo le decimos a Awk que busque la fecha EXCLUSIVAMENTE en la columna de la fecha ($4)?"
echo "--- Tráfico del 12 de Octubre ---"
awk '$4 ~ /12\/Oct\/2015/ { print "IP:", $1, "| Archivo:", $7 }' apache_demo.log


# ---------------------------------------------------------
# DEMO 2: AGRUPACIÓN Y CONTEO (ARREGLOS ASOCIATIVOS)
# ---------------------------------------------------------

# OBJETIVO: Contar cuántas veces aparece cada código de estado HTTP (200, 404, etc.) usando un arreglo en memoria.
# ESPERADO: Imprimirá un resumen dinámico mostrando cuántas veces ocurrió cada código HTTP.
# PREGUNTA: "Si tenemos 1 millón de líneas y queremos saber cuántos errores 404 y cuántos éxitos 200 hubo, no podemos crear una variable para cada código posible manualmente. ¿Cómo usamos la memoria de Awk para crear un 'diccionario' (Arreglo Asociativo) que se cree a sí mismo al vuelo?"
echo -e "\n--- Resumen de Códigos HTTP ---"
awk '
{ record[$9]++ } 
END { 
    for (r in record) {
        print "Código " r, "ha ocurrido", record[r], "veces." 
    }
}' apache_demo.log


# ---------------------------------------------------------
# DEMO 3: DETECCIÓN DE ANOMALÍAS (BÚSQUEDA DEL MÁXIMO)
# ---------------------------------------------------------

# OBJETIVO: Iterar sobre un arreglo en el bloque END para encontrar el cliente (IP) que hizo más peticiones.
# ESPERADO: Detectará que '192.168.1.5' es la IP con más accesos (3 peticiones).
# TIP DOCENTE: Explique que este script es la base real para detectar ataques de denegación de servicio (DDoS) o fuerza bruta en servidores web.
# PREGUNTA: "El servidor está muy lento. Necesitamos bloquear la IP que nos está bombardeando. Si agrupamos todas las IPs en un arreglo... ¿Cómo usamos el bloque 'END' para recorrer ese arreglo, comparar los números y encontrar al culpable?"
echo -e "\n--- Top Cliente (Posible atacante) ---"
awk '
{ ip[$1]++ } 
END { 
    max = 0
    atacante = ""
    for (i in ip) { 
        if (ip[i] > max) { 
            max = ip[i]
            atacante = i 
        } 
    }
    print "La IP más activa es", atacante, "con", max, "peticiones." 
}' apache_demo.log


# ---------------------------------------------------------
# DEMO 4: PARSEO DE LOGS IRREGULARES (CORREO)
# ---------------------------------------------------------

# OBJETIVO: Adaptarse a logs de formato no estructurado (Postfix) buscando prefijos de campo (como 'to=').
# ESPERADO: Extraerá únicamente los mensajes entrantes verificando si el campo 7 comienza con 'to='.
# PREGUNTA: "Los logs de Apache son perfectos y ordenados. Pero los logs de correo cambian de estructura en cada línea. ¿Cómo extraemos a quién le llegó un correo verificando que una columna comience exactamente con 'to=' (^to=)?"
echo -e "\n--- Correos Entrantes (Postfix Logs) ---"
awk '$7 ~ /^to=/ { print "Mensaje recibido:", $7 }' mail_demo.log