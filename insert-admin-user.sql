-- Script para insertar/actualizar el usuario ADMIN.
--
-- Ejemplo de ejecución (ajusta los valores):
--   psql -d <DATABASE_URL> ^
--     -v admin_id='mi_admin_1' ^
--     -v admin_email='admin@tu-dominio.com' ^
--     -v admin_full_name='Administrador' ^
--     -v admin_password_hash='$2a$10$...' ^
--     -v admin_user_code='CP-000001' ^
--     -v admin_alias='' ^
--     -v admin_free_shipping='false' ^
--     -f insert-admin-user.sql
--
-- Nota: `admin_password_hash` debe ser un hash bcrypt (cost 10, como usa el backend).

INSERT INTO "User" (
  "id",
  "email",
  "password_hash",
  "full_name",
  "role",
  "user_code",
  "alias",
  "free_shipping",
  "is_verified",
  "verification_token",
  "created_at",
  "updated_at"
)
VALUES (
  :'admin_id',
  :'admin_email',
  :'admin_password_hash',
  :'admin_full_name',
  'ADMIN',
  :'admin_user_code',
  NULLIF(:'admin_alias', ''),
  ( :'admin_free_shipping' )::boolean,
  true,
  NULL,
  CURRENT_TIMESTAMP,
  CURRENT_TIMESTAMP
)
ON CONFLICT ("email") DO UPDATE SET
  "password_hash" = EXCLUDED."password_hash",
  "full_name" = EXCLUDED."full_name",
  "role" = EXCLUDED."role",
  "user_code" = EXCLUDED."user_code",
  "alias" = EXCLUDED."alias",
  "free_shipping" = EXCLUDED."free_shipping",
  "is_verified" = EXCLUDED."is_verified",
  "verification_token" = EXCLUDED."verification_token",
  "updated_at" = CURRENT_TIMESTAMP;

