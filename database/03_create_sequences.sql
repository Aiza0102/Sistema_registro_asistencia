-- =====================================================
-- Script de Creación de Secuencias
-- Sistema de Registro de Asistencia Estudiantil
-- Candidato: Isaac Daniel Castellar Usta
-- =====================================================

-- Eliminar secuencias si existen (para recreación)
DROP SEQUENCE seq_estudiante;
DROP SEQUENCE seq_asistencia;

-- =====================================================
-- BLOQUE 1 DE COMANDOS SQL: Secuencias
-- =====================================================

-- SUBBLOQUE 1.1 DE COMANDOS SQL: Secuencia para ESTUDIANTE
CREATE SEQUENCE seq_estudiante
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE
    ORDER;

-- SUBBLOQUE 1.2 DE COMANDOS SQL: Secuencia para ASISTENCIA
CREATE SEQUENCE seq_asistencia
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE
    ORDER;

-- =====================================================
-- BLOQUE 2 DE COMANDOS SQL: Triggers para auto-incremento de IDs
-- =====================================================

-- SUBBLOQUE 2.1 DE COMANDOS SQL: Trigger para auto-incremento en ESTUDIANTE
CREATE OR REPLACE TRIGGER trg_estudiante_id
    BEFORE INSERT ON ESTUDIANTE
    FOR EACH ROW
BEGIN
    IF :NEW.id_est IS NULL THEN
        :NEW.id_est := seq_estudiante.NEXTVAL;
    END IF;
END;
/

-- SUBBLOQUE 2.2 DE COMANDOS SQL: Trigger para auto-incremento en ASISTENCIA
CREATE OR REPLACE TRIGGER trg_asistencia_id
    BEFORE INSERT ON ASISTENCIA
    FOR EACH ROW
BEGIN
    IF :NEW.id_asist IS NULL THEN
        :NEW.id_asist := seq_asistencia.NEXTVAL;
    END IF;
END;
/

-- =====================================================
-- BLOQUE 3 DE COMANDOS SQL: Funciones auxiliares para obtener el siguiente ID
-- =====================================================

-- SUBBLOQUE 3.1 DE COMANDOS SQL: Función para obtener el siguiente ID de estudiante
CREATE OR REPLACE FUNCTION fn_next_estudiante_id
RETURN NUMBER
IS
    v_next_id NUMBER;
BEGIN
    SELECT seq_estudiante.NEXTVAL INTO v_next_id FROM DUAL;
    RETURN v_next_id;
END;
/

-- SUBBLOQUE 3.2 DE COMANDOS SQL: Función para obtener el siguiente ID de asistencia
CREATE OR REPLACE FUNCTION fn_next_asistencia_id
RETURN NUMBER
IS
    v_next_id NUMBER;
BEGIN
    SELECT seq_asistencia.NEXTVAL INTO v_next_id FROM DUAL;
    RETURN v_next_id;
END;
/

-- =====================================================
-- BLOQUE 4 DE COMANDOS SQL: Procedimientos para inserción con validaciones
-- =====================================================

-- SUBBLOQUE 4.1 DE COMANDOS SQL: Procedimiento para insertar estudiante con validaciones
CREATE OR REPLACE PROCEDURE sp_insertar_estudiante(
    p_nombre IN VARCHAR2,
    p_correo IN VARCHAR2,
    p_activo IN CHAR DEFAULT 'S',
    p_id_est OUT NUMBER
)
IS
    v_count NUMBER;
BEGIN
    -- Validar que el nombre no esté vacío
    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        RAISE_APPLICATION_ERROR(-20003, 'El nombre del estudiante es obligatorio');
    END IF;
    
    -- Validar que el correo no esté vacío
    IF p_correo IS NULL OR TRIM(p_correo) = '' THEN
        RAISE_APPLICATION_ERROR(-20004, 'El correo del estudiante es obligatorio');
    END IF;
    
    -- Validar que el correo no exista
    SELECT COUNT(*) INTO v_count 
    FROM ESTUDIANTE 
    WHERE UPPER(correo) = UPPER(p_correo);
    
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20005, 'Ya existe un estudiante con este correo electrónico');
    END IF;
    
    -- Validar estado activo
    IF p_activo NOT IN ('S', 'N') THEN
        RAISE_APPLICATION_ERROR(-20006, 'El estado activo debe ser S o N');
    END IF;
    
    -- Insertar estudiante
    INSERT INTO ESTUDIANTE (nombre, correo, activo)
    VALUES (TRIM(p_nombre), LOWER(TRIM(p_correo)), p_activo)
    RETURNING id_est INTO p_id_est;
    
    COMMIT;
    
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- SUBBLOQUE 4.2 DE COMANDOS SQL: Procedimiento para insertar asistencia con validaciones
CREATE OR REPLACE PROCEDURE sp_insertar_asistencia(
    p_id_est IN NUMBER,
    p_fecha_asist IN DATE,
    p_estado IN VARCHAR2,
    p_observacion IN VARCHAR2 DEFAULT NULL,
    p_id_asist OUT NUMBER
)
IS
    v_count NUMBER;
    v_estudiante_activo CHAR(1);
BEGIN
    -- Validar que el estudiante existe y está activo
    SELECT activo INTO v_estudiante_activo
    FROM ESTUDIANTE
    WHERE id_est = p_id_est;
    
    IF v_estudiante_activo != 'S' THEN
        RAISE_APPLICATION_ERROR(-20007, 'El estudiante no está activo');
    END IF;
    
    -- Validar que no exista asistencia para el mismo estudiante en la misma fecha
    SELECT COUNT(*) INTO v_count
    FROM ASISTENCIA
    WHERE id_est = p_id_est 
    AND TRUNC(fecha_asist) = TRUNC(p_fecha_asist);
    
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20008, 'Ya existe un registro de asistencia para este estudiante en esta fecha');
    END IF;
    
    -- Validar que la fecha no sea futura
    IF TRUNC(p_fecha_asist) > TRUNC(SYSDATE) THEN
        RAISE_APPLICATION_ERROR(-20009, 'No se puede registrar asistencia en fecha futura');
    END IF;
    
    -- Validar estado
    IF p_estado NOT IN ('PRESENTE', 'AUSENTE', 'TARDE') THEN
        RAISE_APPLICATION_ERROR(-20010, 'El estado debe ser PRESENTE, AUSENTE o TARDE');
    END IF;
    
    -- Insertar asistencia
    INSERT INTO ASISTENCIA (id_est, fecha_asist, estado, observacion)
    VALUES (p_id_est, TRUNC(p_fecha_asist), p_estado, p_observacion)
    RETURNING id_asist INTO p_id_asist;
    
    COMMIT;
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20011, 'El estudiante especificado no existe');
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- =====================================================
-- BLOQUE 5 DE COMANDOS SQL: Triggers para mensajes de éxito
-- =====================================================

-- SUBBLOQUE 5.1 DE COMANDOS SQL: Trigger para mensaje de éxito al crear asistencia
CREATE OR REPLACE TRIGGER trg_asistencia_mensaje_exito
AFTER INSERT ON ASISTENCIA
FOR EACH ROW
DECLARE
    v_nombre_estudiante VARCHAR2(100);
BEGIN
    SELECT nombre INTO v_nombre_estudiante
    FROM ESTUDIANTE
    WHERE id_est = :NEW.id_est;
    
    DBMS_OUTPUT.PUT_LINE('✓ El estudiante ' || v_nombre_estudiante || ' ha sido registrado exitosamente para el día de hoy');
END;
/

-- SUBBLOQUE 5.2 DE COMANDOS SQL: Trigger para mensaje de éxito al crear estudiante
CREATE OR REPLACE TRIGGER trg_estudiante_mensaje_exito
AFTER INSERT ON ESTUDIANTE
FOR EACH ROW
DECLARE
    v_mensaje VARCHAR2(200);
BEGIN
    v_mensaje := '✓ Estudiante ' || :NEW.nombre || ' (' || :NEW.correo || ') ha sido registrado exitosamente';
    DBMS_OUTPUT.PUT_LINE(v_mensaje);
END;
/

-- SUBBLOQUE 5.3 DE COMANDOS SQL: Trigger para mensaje de éxito al actualizar estudiante
CREATE OR REPLACE TRIGGER trg_estudiante_mensaje_actualizacion
AFTER UPDATE ON ESTUDIANTE
FOR EACH ROW
DECLARE
    v_mensaje VARCHAR2(200);
BEGIN
    v_mensaje := '✓ Estudiante ' || :NEW.nombre || ' ha sido actualizado exitosamente';
    DBMS_OUTPUT.PUT_LINE(v_mensaje);
END;
/

-- =====================================================
-- Mensaje de confirmación
-- =====================================================
PROMPT =====================================================
PROMPT Secuencias creadas exitosamente:
PROMPT - seq_estudiante
PROMPT - seq_asistencia
PROMPT 
PROMPT Triggers de auto-incremento creados
PROMPT Triggers de mensajes de éxito creados
PROMPT Funciones auxiliares creadas
PROMPT Procedimientos de inserción con validaciones creados
PROMPT =====================================================
