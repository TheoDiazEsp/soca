### Fase 1: Generación del par de claves (Criptografía Asimétrica)
El par de claves consiste en una **clave privada** (que nunca sale de tu equipo) y una **clave pública** (que entregas a GitHub para que te identifique).

1.  **Abre tu terminal** y ejecuta:
    ```bash
    ssh-keygen -t ed25519 -C "tu_email@ejemplo.com"
    ```
2.  **Configuración:**
    *   Te preguntará dónde guardarla: Presiona `Enter` para aceptar la ruta por defecto.
    *   Te pedirá una **passphrase** (contraseña): Puedes dejarla vacía para máxima comodidad o añadir una para mayor seguridad.
3.  **Localización:**
    *   En Windows: `C:\Users\TuUsuario\.ssh\id_ed25519.pub`
    *   En Linux/Mac: `/home/tuusuario/.ssh/id_ed25519.pub`

> **Nota Académica:** Estamos utilizando el algoritmo **Ed25519**, basado en curvas elípticas. Es preferible a RSA porque ofrece mayor seguridad con claves mucho más cortas, resultando en un *handshake* más rápido y eficiente. La "clave pública" es el **archivo `.pub`** que contiene la huella digital necesaria para el desafío criptográfico.

---

### Fase 2: Registro en el Centro de Control (GitHub)
GitHub debe conocer tu llave pública para poder verificar tu firma digital.

1.  **Copia tu clave pública al portapapeles:**
    *   **Windows:** `type %userprofile%\.ssh\id_ed25519.pub | clip`
    *   **Linux:** `cat ~/.ssh/id_ed25519.pub` (y selecciona y copia el texto).
2.  **En GitHub:**
    *   Ve a *Settings* > *SSH and GPG keys* > *New SSH key*.
    *   Título: Identifica tu computadora (ej. "Laptop Trabajo").
    *   Key type: Authentication Key.
    *   Pega la clave y guarda.

> **Nota Académica:** Al registrar la clave, GitHub la añade a su base de datos de autorización vinculada a tu usuario. Cada vez que inicias una conexión SSH, el servidor de GitHub envía un "desafío" (un dato aleatorio) cifrado con tu clave pública. Solo tu equipo, poseedor de la clave privada correspondiente, puede descifrarlo y devolver la respuesta correcta, validando tu identidad sin que la clave privada haya viajado nunca por la red.

---

### Fase 3: Configuración del Agente SSH (Persistencia)
Para no tener que escribir la contraseña de la llave (si pusiste una) cada vez, usamos el `ssh-agent`.

*   **En Linux:**
    ```bash
    eval "$(ssh-agent -s)"
    ssh-add ~/.ssh/id_ed25519
    ```
*   **En Windows:** El servicio está integrado, solo actívalo en PowerShell:
    ```powershell
    Start-Service ssh-agent
    # Opcional: Para que inicie siempre con Windows
    Set-Service ssh-agent -StartupType Automatic
    ssh-add $env:USERPROFILE\.ssh\id_ed25519
    ```

> **Nota Académica:** El `ssh-agent` es un **gestor de secretos en memoria**. Mantiene las claves privadas descifradas en la RAM de tu sesión de usuario, permitiendo al cliente SSH firmar las peticiones de autenticación sin acceder al disco duro constantemente. Esto balancea la seguridad (la clave en disco está cifrada) con la usabilidad.

---

### Fase 4: Cambio de protocolo (HTTPS a SSH)
Si ya tenías el proyecto conectado por HTTPS, debes actualizar el origen:

1.  Verifica tu origen actual: `git remote -v`
2.  Cambia la URL a formato SSH:
    ```bash
    git remote set-url origin git@github.com:USUARIO/REPOSITORIO.git
    ```
3.  Prueba la conexión:
    ```bash
    ssh -T git@github.com
    ```
    *Si responde "Hi [Usuario]! You've successfully authenticated...", ya tienes control total.*

---

### Resumen para el Astronauta:
| Paso | Acción | Propósito |
| :--- | :--- | :--- |
| **Generar** | `ssh-keygen` | Crear identidad única. |
| **Registrar** | GitHub Settings | Autorizar tu equipo ante GitHub. |
| **Cargar** | `ssh-add` | Activar tu identidad en el agente local. |
| **Cambiar** | `git remote set-url` | Mover el tráfico de HTTPS a SSH. |

**¿Te ha funcionado el comando `ssh -T git@github.com`?** Si te sale un mensaje de "Permission denied", revisa si copiaste la clave completa (a veces falta el `ssh-ed25519` inicial).
