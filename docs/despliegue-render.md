# Despliegue en Render (API Docker) + Neon (PostgreSQL sin caducidad)

```
 APK ──HTTPS──► Render: web service "selah-api" (Docker) ──SSL──► Neon: PostgreSQL (gratis, sin caducidad de 30 días)
                    ▲
                    └── GitHub Actions (.github/workflows/mantener-activo.yml) cada 10 min
```

## 1. Archivos en el repositorio (`main`)
| Archivo | Para qué |
|---|---|
| `backend/Dockerfile` | Compila y ejecuta la API (Java 17, memoria acotada para 512 MB) |
| `render.yaml` | Blueprint de Render para el servicio web `selah-api` en modo `prod` |
| `.github/workflows/mantener-activo.yml` | Consulta `/actuator/health` cada 10 min para mantener despierto Render |
| `backend/src/main/resources/application.yml` | Lee `DB_URL`, `DB_USER`, `DB_PASSWORD`, `JWT_SECRET`, `SELAH_ADMIN_*` |

## 2. Crear la base PostgreSQL en Neon (sin caducidad)
1. Entra a <https://console.neon.tech> con GitHub o Google y crea un proyecto (plan **Free**).
2. En **Connection Details**, selecciona **Java / JDBC** o copia tu cadena de conexión:
   - Neon muestra algo como: `postgresql://USUARIO:CLAVE@ep-xxxx.aws.neon.tech/neondb?sslmode=require`
   - Para Render sepáralo exactamente así:
     - `DB_URL`: `jdbc:postgresql://ep-xxxx.aws.neon.tech:5432/neondb?sslmode=require` *(sin `USUARIO:CLAVE@` en la URL)*
     - `DB_USER`: `USUARIO` (ej. `neondb_owner`)
     - `DB_PASSWORD`: `CLAVE`

> Flyway crea automáticamente todas las tablas (`V1`..`V9`) y habilita `citext` en el primer arranque.

## 3. Crear el servicio en Render (Blueprint)
1. Entra a <https://dashboard.render.com> → **New + → Blueprint**.
2. Elige este repositorio (`SelahFinance`, rama `main`).
3. Render leerá `render.yaml` y te pedirá completar las 5 variables marcadas como secret/manual:
   - `DB_URL`: `jdbc:postgresql://TU-HOST-NEON:5432/neondb?sslmode=require`
   - `DB_USER`: tu usuario de Neon
   - `DB_PASSWORD`: tu contraseña de Neon
   - `SELAH_ADMIN_EMAIL`: correo del administrador inicial
   - `SELAH_ADMIN_PASSWORD`: contraseña temporal inicial (al primer login la app pedirá cambiarla)
4. Pulsa **Apply** y espera el primer build (~8–12 min en el plan gratuito).

## 4. Activar el ping automático cada 10 min en GitHub Actions
Cuando Render termine y te dé tu URL (ej. `https://selah-api-xxxx.onrender.com`):
1. Verifica en el navegador o PowerShell:
   ```powershell
   curl https://TU-URL.onrender.com/actuator/health
   ```
2. En tu repo de GitHub: **Settings → Secrets and variables → Actions → Variables → New repository variable**:
   - Name: `RENDER_HEALTH_URL`
   - Value: `https://TU-URL.onrender.com/actuator/health`
3. Ve a la pestaña **Actions → Mantener Render activo → Run workflow** para probar el primer ping.

## 5. Generar el APK de pruebas (`--release`)
```powershell
cd mobile
flutter build apk --release --dart-define=API_BASE_URL=https://TU-URL.onrender.com
```
El archivo quedará en `mobile\build\app\outputs\flutter-apk\app-release.apk`.

## 6. Primer ingreso en producción (`prod`)
1. Inicia sesión en el APK con `SELAH_ADMIN_EMAIL` y `SELAH_ADMIN_PASSWORD`.
2. La app pedirá cambiar la contraseña por seguridad la primera vez.
3. Ve a la pestaña **Iglesias** y crea al menos una iglesia (sin iglesias, nadie nuevo podrá registrarse).
4. Opcional: crea cuentas de **Pastor** desde la pestaña **Usuarios**.

## 7. Notas del plan gratuito
- **GitHub Actions `cron`:** GitHub ejecuta tareas programadas con mejor esfuerzo; en horas de mucha carga puede tardar 12–25 min entre ejecuciones.
- **Neon Free (`100 CU-h/mes`):** un ping cada 10 min a `/actuator/health` ejecuta `SELECT 1` en Postgres (~90 CU-h/mes en total si corre 24/7). Si quisieras ahorrar horas de cómputo de Neon, puedes restringir el `cron` en `.github/workflows/mantener-activo.yml` a tu horario activo del día.
- **Seguridad:** nunca subas `DB_PASSWORD`, `JWT_SECRET`, `SELAH_CLAVE_CIFRADO` ni `SELAH_ADMIN_PASSWORD` al repositorio.
