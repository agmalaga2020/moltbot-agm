# Cómo hacer este repositorio privado

Este repositorio (`agmalaga2020/moltbot-agm`) es un **fork** del proyecto público [openclaw/openclaw](https://github.com/openclaw/openclaw). GitHub **no permite cambiar la visibilidad de un fork público a privado** directamente desde los ajustes del repositorio.

A continuación se describen las opciones disponibles:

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

## Referencia

- [GitHub Docs: Setting repository visibility](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/managing-repository-settings/setting-repository-visibility)
- [GitHub Docs: Duplicating a repository](https://docs.github.com/en/repositories/creating-and-managing-repositories/duplicating-a-repository)
