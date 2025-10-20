-- =====================================================
-- Script de Inserción de Datos de Prueba
-- Sistema de Registro de Asistencia Estudiantil
-- Candidato: Isaac Daniel Castellar Usta
-- =====================================================

-- Limpiar datos existentes (opcional - solo para pruebas)
-- DELETE FROM ASISTENCIA;
-- DELETE FROM ESTUDIANTE;

-- =====================================================
-- BLOQUE 1 DE COMANDOS SQL: Inserción de Estudiantes de Prueba
-- =====================================================

-- SUBBLOQUE 1.1 DE COMANDOS SQL: Estudiante 1: María González
INSERT INTO ESTUDIANTE (id_est, nombre, correo, activo) 
VALUES (seq_estudiante.NEXTVAL, 'María González Pérez', 'maria.gonzalez@universidad.edu', 'S');

-- SUBBLOQUE 1.2 DE COMANDOS SQL: Estudiante 2: Carlos Rodríguez
INSERT INTO ESTUDIANTE (id_est, nombre, correo, activo) 
VALUES (seq_estudiante.NEXTVAL, 'Carlos Rodríguez Silva', 'carlos.rodriguez@universidad.edu', 'S');

-- SUBBLOQUE 1.3 DE COMANDOS SQL: Estudiante 3: Ana Martínez
INSERT INTO ESTUDIANTE (id_est, nombre, correo, activo) 
VALUES (seq_estudiante.NEXTVAL, 'Ana Martínez López', 'ana.martinez@universidad.edu', 'S');

-- SUBBLOQUE 1.4 DE COMANDOS SQL: Estudiante 4: Luis Fernández (Inactivo para pruebas)
INSERT INTO ESTUDIANTE (id_est, nombre, correo, activo) 
VALUES (seq_estudiante.NEXTVAL, 'Luis Fernández García', 'luis.fernandez@universidad.edu', 'N');

-- SUBBLOQUE 1.5 DE COMANDOS SQL: Estudiante 5: Carmen Ruiz
INSERT INTO ESTUDIANTE (id_est, nombre, correo, activo) 
VALUES (seq_estudiante.NEXTVAL, 'Carmen Ruiz Díaz', 'carmen.ruiz@universidad.edu', 'S');

-- =====================================================
-- BLOQUE 2 DE COMANDOS SQL: Inserción de Registros de Asistencia de Prueba
-- =====================================================

-- Obtener IDs de estudiantes para las asistencias
-- (En un entorno real, estos IDs se obtendrían dinámicamente)

-- SUBBLOQUE 2.1 DE COMANDOS SQL: Asistencias para María González (ID: 1)
INSERT INTO ASISTENCIA (id_asist, id_est, fecha_asist, estado, observacion)
VALUES (seq_asistencia.NEXTVAL, 1, SYSDATE - 5, 'PRESENTE', 'Asistencia puntual');

INSERT INTO ASISTENCIA (id_asist, id_est, fecha_asist, estado, observacion)
VALUES (seq_asistencia.NEXTVAL, 1, SYSDATE - 3, 'PRESENTE', 'Participó activamente en clase');

INSERT INTO ASISTENCIA (id_asist, id_est, fecha_asist, estado, observacion)
VALUES (seq_asistencia.NEXTVAL, 1, SYSDATE - 1, 'TARDE', 'Llegó 10 minutos tarde por tráfico');

-- SUBBLOQUE 2.2 DE COMANDOS SQL: Asistencias para Carlos Rodríguez (ID: 2)
INSERT INTO ASISTENCIA (id_asist, id_est, fecha_asist, estado, observacion)
VALUES (seq_asistencia.NEXTVAL, 2, SYSDATE - 4, 'PRESENTE', 'Excelente participación');

INSERT INTO ASISTENCIA (id_asist, id_est, fecha_asist, estado, observacion)
VALUES (seq_asistencia.NEXTVAL, 2, SYSDATE - 2, 'AUSENTE', 'Justificó ausencia por enfermedad');

INSERT INTO ASISTENCIA (id_asist, id_est, fecha_asist, estado, observacion)
VALUES (seq_asistencia.NEXTVAL, 2, SYSDATE, 'PRESENTE', 'Asistencia normal');

-- SUBBLOQUE 2.3 DE COMANDOS SQL: Asistencias para Ana Martínez (ID: 3)
INSERT INTO ASISTENCIA (id_asist, id_est, fecha_asist, estado, observacion)
VALUES (seq_asistencia.NEXTVAL, 3, SYSDATE - 6, 'PRESENTE', 'Muy atenta en clase');

INSERT INTO ASISTENCIA (id_asist, id_est, fecha_asist, estado, observacion)
VALUES (seq_asistencia.NEXTVAL, 3, SYSDATE - 4, 'TARDE', 'Llegó tarde por problemas de transporte');

INSERT INTO ASISTENCIA (id_asist, id_est, fecha_asist, estado, observacion)
VALUES (seq_asistencia.NEXTVAL, 3, SYSDATE - 2, 'PRESENTE', 'Realizó excelente presentación');

-- SUBBLOQUE 2.4 DE COMANDOS SQL: Asistencias para Carmen Ruiz (ID: 5)
INSERT INTO ASISTENCIA (id_asist, id_est, fecha_asist, estado, observacion)
VALUES (seq_asistencia.NEXTVAL, 5, SYSDATE - 5, 'PRESENTE', 'Participación destacada');

INSERT INTO ASISTENCIA (id_asist, id_est, fecha_asist, estado, observacion)
VALUES (seq_asistencia.NEXTVAL, 5, SYSDATE - 3, 'AUSENTE', 'Ausencia justificada por cita médica');

INSERT INTO ASISTENCIA (id_asist, id_est, fecha_asist, estado, observacion)
VALUES (seq_asistencia.NEXTVAL, 5, SYSDATE - 1, 'PRESENTE', 'Asistencia puntual y participativa');

-- =====================================================
-- BLOQUE 3 DE COMANDOS SQL: Script alternativo usando procedimientos almacenados
-- =====================================================

/*
-- Ejemplo de inserción usando los procedimientos creados
DECLARE
    v_id_est NUMBER;
    v_id_asist NUMBER;
BEGIN
    -- Insertar estudiante usando procedimiento
    sp_insertar_estudiante(
        p_nombre => 'Pedro Sánchez',
        p_correo => 'pedro.sanchez@universidad.edu',
        p_activo => 'S',
        p_id_est => v_id_est
    );
    
    -- Insertar asistencia usando procedimiento
    sp_insertar_asistencia(
        p_id_est => v_id_est,
        p_fecha_asist => SYSDATE,
        p_estado => 'PRESENTE',
        p_observacion => 'Primera asistencia del estudiante',
        p_id_asist => v_id_asist
    );
    
    DBMS_OUTPUT.PUT_LINE('Estudiante creado con ID: ' || v_id_est);
    DBMS_OUTPUT.PUT_LINE('Asistencia creada con ID: ' || v_id_asist);
END;
/
*/

-- =====================================================
-- BLOQUE 4 DE COMANDOS SQL: Consultas de verificación
-- =====================================================

-- SUBBLOQUE 4.1 DE COMANDOS SQL: Verificar estudiantes insertados
PROMPT =====================================================
PROMPT Verificación de estudiantes insertados:
PROMPT =====================================================

SELECT 
    id_est,
    nombre,
    correo,
    activo,
    fecha_creacion
FROM ESTUDIANTE
ORDER BY id_est;

-- SUBBLOQUE 4.2 DE COMANDOS SQL: Verificar asistencias insertadas
PROMPT =====================================================
PROMPT Verificación de asistencias insertadas:
PROMPT =====================================================

SELECT 
    a.id_asist,
    e.nombre AS estudiante,
    a.fecha_asist,
    a.estado,
    a.observacion
FROM ASISTENCIA a
INNER JOIN ESTUDIANTE e ON a.id_est = e.id_est
ORDER BY a.fecha_asist DESC, e.nombre;

-- SUBBLOQUE 4.3 DE COMANDOS SQL: Estadísticas de asistencia
PROMPT =====================================================
PROMPT Estadísticas de asistencia:
PROMPT =====================================================

SELECT 
    estado,
    COUNT(*) AS cantidad,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM ASISTENCIA), 2) AS porcentaje
FROM ASISTENCIA
GROUP BY estado
ORDER BY cantidad DESC;

-- SUBBLOQUE 4.4 DE COMANDOS SQL: Verificar triggers de fechas automáticas
PROMPT =====================================================
PROMPT Verificación de triggers de fechas automáticas:
PROMPT =====================================================

SELECT 
    'ESTUDIANTE' AS tabla,
    COUNT(*) AS total_registros,
    COUNT(fecha_creacion) AS con_fecha_creacion,
    COUNT(fecha_modificacion) AS con_fecha_modificacion
FROM ESTUDIANTE
UNION ALL
SELECT 
    'ASISTENCIA' AS tabla,
    COUNT(*) AS total_registros,
    COUNT(fecha_creacion) AS con_fecha_creacion,
    COUNT(fecha_modificacion) AS con_fecha_modificacion
FROM ASISTENCIA;

-- =====================================================
-- BLOQUE 5 DE COMANDOS SQL: Mensaje de confirmación
-- =====================================================
PROMPT =====================================================
PROMPT Datos de prueba insertados exitosamente:
PROMPT - 5 estudiantes (4 activos, 1 inactivo)
PROMPT - 12 registros de asistencia
PROMPT 
PROMPT Distribución de asistencias:
PROMPT - PRESENTE: 8 registros
PROMPT - AUSENTE: 2 registros  
PROMPT - TARDE: 2 registros
PROMPT 
PROMPT Triggers activos:
PROMPT - Fechas automáticas (creación y modificación)
PROMPT - Validaciones de duplicados y fechas futuras
PROMPT - Mensajes de éxito al crear registros
PROMPT - Validaciones de correos únicos y campos obligatorios
PROMPT =====================================================

COMMIT;
