-- Archivo de inicialización de la base de datos Move X
-- Este archivo se ejecuta automáticamente cuando se crea el contenedor por primera vez

USE move_x;

-- Mensaje de confirmación
SELECT 'Base de datos Move X inicializada correctamente' AS message;

-- NOTA: Las tablas serán creadas automáticamente por TypeORM con synchronize: true
-- Esto asegura que la estructura de la base de datos siempre coincida con las entidades