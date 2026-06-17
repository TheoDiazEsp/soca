#!/bin/bash
# ==========================================
# Autor: Instructor Sysadmin / Antigravity IDE
# Fecha: 2026-06-15
# Tema: Guía Docente - Automatización Avanzada con sed (Virtual Hosts)
# Versión: 10.0
# Uso: Copiar y pegar cada bloque en la terminal. Usar las preguntas
#      predefinidas ANTES de ejecutar el código para fomentar la deducción.
# ==========================================

# ---------------------------------------------------------
# SETUP INICIAL: CREACIÓN DEL ENTORNO SIMULADO (MOCK)
# ---------------------------------------------------------
# (Ejecute esto rápido para preparar el archivo de prueba)
cat << 'EOF' > httpd.conf
# configuraciones globales...
Listen 80
#<VirtualHost *:80>
#    ServerAdmin webmaster@dummy-host.example.com
#    DocumentRoot /www/docs/dummy-host.example.com
#    ServerName dummy-host.example.com
#    ErrorLog logs/dummy-host-error_log
#</VirtualHost>
# más configuraciones...
EOF


# ---------------------------------------------------------
# DEMO 1: EXTRACCIÓN DE BLOQUES POR PATRÓN (RANGOS EN SED)
# ---------------------------------------------------------

# 🎯 OBJETIVO: Usar sed para extraer un bloque de texto que inicia y termina con un patrón específico, ignorando el resto del archivo.
# ✅ ESPERADO: Extraerá únicamente las 7 líneas del VirtualHost comentado y las guardará en 'vhost_raw.txt'.
# 🗣️ TIP DOCENTE: Explique que '-n' apaga la impresión automática de sed, y la letra 'p' al final le dice "solo imprime (print) las líneas que coincidan con este rango".
# ❓ PREGUNTA A LA CLASE: "Tenemos el archivo de configuración principal de Apache que tiene 2,000 líneas. Necesitamos sacar solo la plantilla de VirtualHost que está por el medio. ¿Vamos a abrir 'nano' y hacer scroll por 10 minutos para copiar y pegar?"
sed -n '/^#<VirtualHost/,/^#<\/VirtualHost/p' httpd.conf > vhost_raw.txt
cat vhost_raw.txt


# ---------------------------------------------------------
# DEMO 2: LIMPIEZA MASIVA (UNCOMMENTING)
# ---------------------------------------------------------

# 🎯 OBJETIVO: Remover el símbolo '#' solo al inicio de la línea para activar la configuración.
# ✅ ESPERADO: Generará 'template.txt' donde el bloque ya no está comentado.
# ❓ PREGUNTA A LA CLASE: "Ya tenemos nuestro bloque, pero está deshabilitado (comentado con '#'). Para descomentar 7 líneas a la vez usando Expresiones Regulares, ¿qué símbolo usamos para indicar 'buscar solo al INICIO de la línea'?"
sed 's/^#//' vhost_raw.txt > template.txt
echo -e "\n--- Plantilla Limpia ---"
cat template.txt


# ---------------------------------------------------------
# DEMO 3: INYECCIÓN DE VARIABLES Y CREACIÓN DEL ARCHIVO
# ---------------------------------------------------------

# 🎯 OBJETIVO: Reemplazar el dominio genérico de la plantilla por un dominio dinámico inyectado desde una variable.
# ✅ ESPERADO: Creará un archivo 'ventas.miempresa.com.conf' listo para usarse en Apache, con los datos correctos.
# ❓ PREGUNTA A LA CLASE: "Si tenemos que desplegar 50 sitios web hoy, no podemos editar cada plantilla a mano. ¿Cómo cruzamos el poder de las variables de Bash con la función de sustitución de sed?"
NUEVO_DOMINIO="ventas.miempresa.com"
sed "s/dummy-host.example.com/$NUEVO_DOMINIO/g" template.txt > "${NUEVO_DOMINIO}.conf"

echo -e "\n--- Configuración Generada para $NUEVO_DOMINIO ---"
cat "${NUEVO_DOMINIO}.conf"


# ---------------------------------------------------------
# DEMO 4: INSERCIÓN DE BLOQUES MULTILÍNEA CON SED (comando 'i')
# ---------------------------------------------------------

# 🎯 OBJETIVO: Insertar nuevas líneas de configuración EXACTAMENTE antes de la etiqueta de cierre del VirtualHost.
# ✅ ESPERADO: Encontrará la etiqueta '</VirtualHost>' e insertará (comando 'i') un bloque '<Directory>' con restricciones de IP justo antes de ella.
# 🗣️ TIP DOCENTE: Preste especial atención a las barras invertidas '\' y '\n'. Explique que el comando 'i' de sed significa "Insertar ANTES de la coincidencia".
# ❓ PREGUNTA A LA CLASE: "El cliente de Ventas nos pide que su sitio web sea privado y solo accesible desde la red local. Tenemos que inyectar 4 líneas de seguridad justo antes del cierre del archivo. ¿Cómo le decimos a sed que inserte texto en medio del archivo sin borrar nada?"
RESTRICCION="    <Directory /www/docs/$NUEVO_DOMINIO>\n        Order allow,deny\n        Allow from 192.168.0.0/24\n    </Directory>\n"

sed -i "/<\/VirtualHost>/i $RESTRICCION" "${NUEVO_DOMINIO}.conf"

echo -e "\n--- Configuración Final con Seguridad Inyectada ---"
cat "${NUEVO_DOMINIO}.conf"