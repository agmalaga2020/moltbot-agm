# Cómo hacer este repositorio privado y mantenerlo actualizado

Este repositorio (`agmalaga2020/moltbot-agm`) es un **fork** del proyecto público [openclaw/openclaw](https://github.com/openclaw/openclaw). GitHub **no permite cambiar la visibilidad de un fork público a privado** directamente desde los ajustes del repositorio.

A continuación se describen las opciones para hacerlo privado, y al final se explica **cómo seguir recibiendo actualizaciones del proyecto original** incluso en un repositorio privado.

---

## Opción 1: Duplicar como repositorio privado (recomendado)

Crea una copia independiente (no fork) del proyecto en un repositorio privado nuevo:

```bash
# 1. Clona el repositorio actual como "bare"
git clone --bare https://github.com/agmalaga2020/moltbot-agm.git

# 2. Crea un nuevo repositorio privado en GitHub (desde la web o con gh CLI)
gh repo create agmalaga2020/moltbot-agm-private --private

# 3. Sube el código al nuevo repositorio privado
cd moltbot-agm.git
git push --mirror https://github.com/agmalaga2020/moltbot-agm-private.git

# 4. Limpia el clon bare temporal
cd ..
rm -rf moltbot-agm.git
```

Después puedes clonar tu nuevo repositorio privado:

```bash
git clone https://github.com/agmalaga2020/moltbot-agm-private.git
```

> **Nota:** Este nuevo repositorio no estará vinculado como fork, por lo que no podrás enviar Pull Requests directamente al proyecto original desde él.

---

## Opción 2: Importar con GitHub Importer

1. Ve a [https://github.com/new/import](https://github.com/new/import).
2. En **"Your old repository's clone URL"**, introduce:
   ```
   https://github.com/agmalaga2020/moltbot-agm.git
   ```
3. Elige un nombre para el nuevo repositorio.
4. Selecciona **Private** como visibilidad.
5. Haz clic en **Begin import**.

---

## Opción 3: Contactar a GitHub Support

Si necesitas que este mismo repositorio (con la misma URL) sea privado:

1. Ve a [https://support.github.com/contact](https://support.github.com/contact).
2. Solicita que **desvinculen el fork** del repositorio original.
3. Una vez desvinculado, podrás cambiar la visibilidad desde:
   **Settings → General → Danger Zone → Change repository visibility**.

> **Nota:** Esta opción requiere un plan de GitHub que soporte repositorios privados (GitHub Free incluye repositorios privados ilimitados).

---

## Cambiar visibilidad de un repositorio no-fork

Si en algún momento este repositorio deja de ser un fork (por ejemplo, tras la Opción 3), puedes cambiar la visibilidad así:

1. Ve a la página del repositorio en GitHub.
2. Haz clic en **Settings** (Configuración).
3. Desplázate hasta la sección **Danger Zone**.
4. Haz clic en **Change repository visibility**.
5. Selecciona **Make private**.
6. Confirma escribiendo el nombre del repositorio.

---

## Proteger contra push/commit accidentales (modo solo lectura)

Si quieres mantener este repositorio abierto solo para **ver las actualizaciones** del proyecto original, sin riesgo de subir datos privados accidentalmente, puedes configurarlo como **solo lectura**.

### Configuración rápida

Ejecuta el script incluido en el repositorio:

```bash
chmod +x scripts/setup-readonly.sh
./scripts/setup-readonly.sh
```

Esto aplica dos protecciones:

1. **Deshabilita la URL de push** para `origin` — cualquier `git push` fallará inmediatamente.
2. **Instala un hook `pre-push`** como red de seguridad adicional — muestra un mensaje claro si intentas hacer push.

### Qué puedes seguir haciendo

| Comando | ¿Funciona? | Descripción |
|---------|------------|-------------|
| `git fetch` | ✅ Sí | Descargar actualizaciones |
| `git pull` | ✅ Sí | Descargar y aplicar actualizaciones |
| `git log` | ✅ Sí | Ver historial |
| `git diff` | ✅ Sí | Comparar cambios |
| `git push` | ❌ No | Bloqueado para proteger datos privados |

### Deshacer la protección

Si en algún momento necesitas volver a habilitar push:

```bash
./scripts/setup-readonly.sh --undo
```

O para hacer un push puntual sin desactivar la protección:

```bash
git push --no-verify
```

---

## Recibir actualizaciones del proyecto original (upstream)

**Sí, puedes tener un repositorio privado y seguir recibiendo actualizaciones del proyecto original.** Solo necesitas configurar el repositorio original como un "remote" adicional llamado `upstream`.

### Configuración inicial (una sola vez)

Después de clonar tu repositorio privado, añade el proyecto original como remote:

```bash
cd moltbot-agm-private   # o el nombre de tu repo privado

# Añade el repositorio original como "upstream"
git remote add upstream https://github.com/openclaw/openclaw.git

# Verifica que tienes ambos remotes
git remote -v
# origin    https://github.com/agmalaga2020/moltbot-agm-private.git (fetch)
# origin    https://github.com/agmalaga2020/moltbot-agm-private.git (push)
# upstream  https://github.com/openclaw/openclaw.git (fetch)
# upstream  https://github.com/openclaw/openclaw.git (push)
```

### Ver las actualizaciones disponibles

```bash
# Descarga los cambios del proyecto original (no modifica tu código)
git fetch upstream

# Compara tu rama principal con la del proyecto original
git log --oneline main..upstream/main

# Ver un resumen de los archivos que cambiaron
git diff --stat main..upstream/main
```

### Aplicar las actualizaciones

Cuando quieras incorporar los cambios del proyecto original:

```bash
# Asegúrate de estar en tu rama principal
git checkout main

# Opción A: Merge (mantiene el historial de ambos lados)
git merge upstream/main

# Opción B: Rebase (historial más lineal, recomendado si no tienes muchos cambios propios)
git rebase upstream/main

# Sube los cambios a tu repositorio privado
git push origin main
```

### Resolver conflictos

Si has hecho cambios propios que entran en conflicto con las actualizaciones del proyecto original:

```bash
# Después de un merge o rebase con conflictos, Git te indicará qué archivos resolver
git status

# Edita los archivos con conflictos, luego:
git add <archivo-resuelto>

# Si usaste merge:
git commit

# Si usaste rebase:
git rebase --continue
```

### Automatizar la comprobación (opcional)

Puedes crear un GitHub Action en tu repositorio privado que te notifique cuando haya nuevas actualizaciones disponibles. Crea el archivo `.github/workflows/check-upstream.yml`:

```yaml
name: Comprobar actualizaciones upstream

on:
  schedule:
    - cron: '0 9 * * 1'  # Cada lunes a las 9:00 UTC
  workflow_dispatch:       # También se puede ejecutar manualmente

jobs:
  check-upstream:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: Añadir upstream y comparar
        run: |
          git remote add upstream https://github.com/openclaw/openclaw.git
          git fetch upstream
          BEHIND=$(git rev-list --count main..upstream/main)
          if [ "$BEHIND" -gt 0 ]; then
            echo "⚠️ Tu repositorio está $BEHIND commits detrás del proyecto original."
            echo "Ejecuta: git fetch upstream && git merge upstream/main"
          else
            echo "✅ Tu repositorio está al día con el proyecto original."
          fi
```

### Resumen visual

```
┌──────────────────────────┐         ┌──────────────────────────┐
│  openclaw/openclaw       │         │  tu-repo-privado         │
│  (público, original)     │────────▶│  (privado, tu copia)     │
│                          │  fetch  │                          │
│  upstream/main           │  merge  │  origin/main             │
└──────────────────────────┘         └──────────────────────────┘
```

---

## Referencia

- [GitHub Docs: Setting repository visibility](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/managing-repository-settings/setting-repository-visibility)
- [GitHub Docs: Duplicating a repository](https://docs.github.com/en/repositories/creating-and-managing-repositories/duplicating-a-repository)
- [GitHub Docs: Configuring a remote for a fork](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/configuring-a-remote-repository-for-a-fork)
- [GitHub Docs: Syncing a fork](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/syncing-a-fork)
