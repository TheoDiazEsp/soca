#!/bin/bash
# ==========================================
# Autor: Instructor Sysadmin / Antigravity IDE
# Fecha: 2026-06-15
# Tema: Guía Docente - Automatización con Bucles (for, while, Menús)
# Versión: 7.0
# Uso: Copiar y pegar cada bloque en la terminal. Usar las preguntas
#      predefinidas ANTES de ejecutar el código para fomentar la deducción.
# ==========================================

# ---------------------------------------------------------
# DEMO 1: EL BUCLE FOR Y EL CONTROL DE SALTO (CONTINUE)
# ---------------------------------------------------------

# OBJETIVO: Iterar dinámicamente sobre los archivos actuales y usar 'continue' para filtrar.
# ESPERADO: Evaluará todos los elementos de la carpeta, pero ignorará los archivos regulares, imprimiendo únicamente los directorios.
# TIP DOCENTE: Explique que el asterisco (*) es procesado por Bash antes que el bucle comience (Globbing), convirtiéndose en una lista gigante separada por espacios.
# PREGUNTA: "Si tenemos una carpeta con 10,000 archivos y solo queremos aplicarle permisos a los subdirectorios... ¿Cómo le decimos al bucle 'ignora esto y pasa de inmediato al siguiente elemento'?"
for item in *; do
    # Si NO es un directorio, salta a la siguiente iteración
    [ ! -d "$item" ] && continue 
    
    echo "Directorio detectado: $item"
done


# ---------------------------------------------------------
# DEMO 2: BUCLES CONDICIONALES (WHILE) Y MATEMÁTICAS
# ---------------------------------------------------------

# OBJETIVO: Crear un temporizador descendente usando 'while' y la sintaxis matemática avanzada '(( ))'.
# ESPERADO: Imprimirá un conteo en la misma línea (gracias a echo -n) pausando 1 segundo entre cada número.
# PREGUNTA: "Si estamos programando un script para reiniciar un servidor web, ¿cómo hacemos para que espere y muestre un conteo de 5 segundos antes de apagar el servicio?"
COUNT=3
echo -n "Reiniciando en: "

while (( COUNT > 0 )); do
    echo -n "$COUNT... "
    sleep 1
    (( COUNT-- ))
done
echo "¡Reinicio ejecutado!"


# ---------------------------------------------------------
# DEMO 3: LECTURA DE ARCHIVOS LÍNEA POR LÍNEA (WHILE READ)
# ---------------------------------------------------------

# OBJETIVO: Leer un archivo de texto como fuente de datos para automatizar tareas (ej. Pings masivos).
# ESPERADO: Crearemos un archivo temporal con dos IPs (una real, una falsa). El bucle leerá cada una y ejecutará un ping real.
# TIP DOCENTE: Destaque la redirección '<' al final del bucle ('done < archivo'). Es la forma más eficiente y nativa de inyectar datos en Bash sin usar comandos externos como 'cat'.
# PREGUNTA: "El jefe nos da un archivo TXT con 50 IPs y nos pide verificar cuáles están caídas. ¿Vamos a escribir 'ping' 50 veces a mano? ¿Cómo inyectamos ese archivo directamente al motor de nuestro script?"

# A) Generamos el archivo de prueba silenciosamente
echo -e "8.8.8.8\n203.0.113.50" > servidores_demo.txt

# B) Ejecutamos el bucle lector
echo "Iniciando escaneo masivo..."
while read ip_target; do
    ping -c 1 "$ip_target" > /dev/null 2>&1 && echo "$ip_target: VIVO" || echo "$ip_target: CAÍDO"
done < servidores_demo.txt


# ---------------------------------------------------------
# DEMO 4: EL MENÚ DE OPERADOR (INFINITE LOOP + CASE)
# ---------------------------------------------------------

# OBJETIVO: Combinar 'while true', 'read' y 'case' para crear una interfaz de usuario persistente (front-end de consola).
# ESPERADO: La pantalla se limpiará y mostrará un menú ininterrumpido. Solo se detendrá si el usuario presiona la letra 's' (que invoca 'break').
# PREGUNTA: "Queremos darle a un técnico de soporte una herramienta para ver logs, pero no queremos darle acceso libre a la terminal. ¿Cómo construimos un menú 'trampa' del cual no pueda salir a menos que elija una opción específica?"
while true; do
    clear
    echo "================================="
    echo "   MENÚ DE OPERACIONES TÁCTICAS  "
    echo "================================="
    echo "  [a] Ver fecha y hora del sistema"
    echo "  [b] Ver estado de la memoria"
    echo "  [s] Salir de la herramienta"
    echo "================================="
    
    # Capturamos 1 sola tecla en silencio
    read -n 1 -s -p "Seleccione una opción: " OPCION
    echo ""
    
    case "$OPCION" in
        a) 
            date 
            ;;
        b) 
            free -m 
            ;;
        s) 
            echo "Cerrando sesión de operador. ¡Adiós!"
            break 
            ;;
        *) 
            echo "Opción inválida. Intente de nuevo." 
            ;;
    esac
    
    # Pausa para que el usuario lea el resultado antes de limpiar la pantalla
    read -n 1 -s -p "Presione cualquier tecla para continuar..."
done