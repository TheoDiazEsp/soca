#!/bin/bash
# ==========================================
# Autor: Instructor Sysadmin / Antigravity IDE
# Fecha: 2026-06-15
# Tema: Guía Docente - Transición de Bash a Perl (Arrays, Subs, STDIN)
# Versión: 14.0
# Uso: Copiar y pegar cada bloque en la terminal. Usar las preguntas
#      predefinidas ANTES de ejecutar el código para fomentar la deducción.
# ==========================================

# ---------------------------------------------------------
# DEMO 1: EJECUCIÓN DIRECTA (ONE-LINERS)
# ---------------------------------------------------------

# 🎯 OBJETIVO: Demostrar que Perl no tiene una "shell interactiva" nativa como Bash, pero puede ejecutar código directamente con la bandera '-e'.
# ✅ ESPERADO: Imprimirá la versión de Perl instalada y luego ejecutará un "Hola Mundo" sin necesidad de crear un archivo .pl.
# ❓ PREGUNTA A LA CLASE: "Bash nos permite escribir comandos sueltos en la terminal. Perl es un lenguaje compilado en tiempo de ejecución (JIT). ¿Cómo ejecutamos una instrucción rápida en Perl sin tener que abrir un editor de texto?"
perl -v | head -n 2
echo "--- Ejecución One-Liner ---"
perl -e 'print("Hola Mundo desde Perl!\n");'


# ---------------------------------------------------------
# DEMO 2: ESCALARES ($) VS ARREGLOS (@) Y ARGUMENTOS (ARGV)
# ---------------------------------------------------------

# 🎯 OBJETIVO: Contrastar el manejo de argumentos en Bash ($1, $2, $@) con los Arreglos de Perl (@ARGV) y su casteo a Escalares (scalar).
# ✅ ESPERADO: Perl leerá los argumentos inyectados, contará el total (casteando el array a escalar) y usará un bucle 'foreach' para iterar.
# 🗣️ TIP DOCENTE: Haga énfasis en los prefijos de Perl: '$' significa UNO (Escalar/String/Número), '@' significa VARIOS (Array/Lista). Por eso el arreglo es @ARGV, pero el primer elemento es $ARGV[0].
# ❓ PREGUNTA A LA CLASE: "En Bash usamos '$#' para saber cuántos argumentos nos pasaron. En Perl no hay símbolos raros, todo se basa en listas. ¿Cómo le decimos a Perl que convierta una lista (@ARGV) en un simple número entero?"

cat << 'EOF' > argumentos.pl
#!/usr/bin/perl
# Convertir el array a un número entero (scalar)
my $total_args = scalar @ARGV;
print "Total de argumentos recibidos: $total_args\n";

# Bucle foreach nativo
foreach my $arg (@ARGV) {
    print "Procesando: $arg\n";
}
EOF

echo -e "\n--- Ejecutando Script Perl con Argumentos ---"
perl argumentos.pl "ServidorWeb" "BaseDatos" "Cache"


# ---------------------------------------------------------
# DEMO 3: LÓGICA INVERSA (UNLESS) Y OPERADORES DE COMPARACIÓN
# ---------------------------------------------------------

# 🎯 OBJETIVO: Introducir la palabra clave 'unless' como alternativa semántica y elegante a 'if (! condition)'.
# ✅ ESPERADO: Como NO le pasaremos argumentos, la condición 'unless' se activará advirtiendo del error.
# ❓ PREGUNTA A LA CLASE: "En Bash, si queremos comprobar que algo NO ocurrió, usamos el signo de exclamación '!'. Si Perl fue diseñado para ser un lenguaje muy cercano al idioma inglés hablado, ¿qué palabra usarían en lugar de 'if not'?"

cat << 'EOF' > logica.pl
#!/usr/bin/perl
my $conteo = scalar @ARGV;

# 'unless' ejecuta el bloque si la condición es FALSA
unless ($conteo > 0) {
    print "🚨 ADVERTENCIA: No se proporcionaron argumentos. Abortando.\n";
    exit 1;
}
print "Todo en orden.\n";
EOF

echo -e "\n--- Evaluando Lógica Inversa ---"
perl logica.pl


# ---------------------------------------------------------
# DEMO 4: ENTRADAS (<STDIN>), LIMPIEZA (CHOMP) Y SUBRUTINAS
# ---------------------------------------------------------

# 🎯 OBJETIVO: Demostrar cómo encapsular código en subrutinas ('sub'), cómo leer del teclado de forma nativa ('<STDIN>') y por qué es obligatorio usar 'chomp'.
# ✅ ESPERADO: Pedirá un nombre, el usuario lo escribirá, se le quitará el salto de línea residual (chomp) y lo retornará al flujo principal.
# 🗣️ TIP DOCENTE: Ejecute esto y explique por qué `use strict;` es el mejor amigo del programador. Obliga a declarar variables con `my`, evitando el 90% de los errores de tipeo que plagan a los scripts de Bash convencionales.
# ❓ PREGUNTA A LA CLASE: "Cuando en Bash usamos 'read', captura lo que escribimos. Pero en lenguajes como Perl o C, leer del teclado (<STDIN>) también captura la tecla 'Enter' invisible (\n). ¿Cómo "masticamos" o limpiamos ese 'Enter' para que no rompa nuestro texto?"

cat << 'EOF' > interactivo.pl
#!/usr/bin/perl
use strict; # Obliga a escribir código seguro y declarar variables

# Definición de la subrutina (función)
sub prompt_user {
    my $input;
    # $_[0] es el primer argumento pasado a la función
    print($_[0]); 
    
    # Capturamos del teclado
    $input = <STDIN>;
    
    # 'chomp' mastica/elimina el salto de línea final
    chomp($input);
    
    return $input;
}

# Flujo principal
my $nombre = prompt_user("✍️  Ingrese el nombre del nuevo usuario: ");
print "✅ Usuario '$nombre' preparado para ser provisionado.\n";
EOF

echo -e "\n--- Ejecutando Script Interactivo ---"
perl interactivo.pl