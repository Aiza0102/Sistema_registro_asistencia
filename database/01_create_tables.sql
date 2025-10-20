-- =====================================================
-- Script de Creación de Tablas
-- Sistema de Registro de Asistencia Estudiantil
-- Candidato: Isaac Daniel Castellar Usta
-- =====================================================

-- Eliminar tablas si existen (para recreación)
DROP TABLE ASISTENCIA CASCADE CONSTRAINTS;
DROP TABLE ESTUDIANTE CASCADE CONSTRAINTS;

-- =====================================================
-- BLOQUE 1 DE COMANDOS SQL: ESTUDIANTE
-- =====================================================
CREATE TABLE ESTUDIANTE (
    id_est NUMBER NOT NULL,
    nombre VARCHAR2(100) NOT NULL,
    correo VARCHAR2(120) NOT NULL,
    activo CHAR(1) DEFAULT 'S' NOT NULL,
    fecha_creacion DATE DEFAULT SYSDATE,
    fecha_modificacion DATE DEFAULT SYSDATE,
    CONSTRAINT pk_estudiante PRIMARY KEY (id_est),
    CONSTRAINT ck_estudiante_activo CHECK (activo IN ('S', 'N')),
    CONSTRAINT uk_estudiante_correo UNIQUE (correo)
);

-- SUBBLOQUE 1.1 DE COMANDOS SQL: Comentarios para la tabla ESTUDIANTE
COMMENT ON TABLE ESTUDIANTE IS 'Tabla que almacena la información de los estudiantes';
COMMENT ON COLUMN ESTUDIANTE.id_est IS 'Identificador único del estudiante (PK)';
COMMENT ON COLUMN ESTUDIANTE.nombre IS 'Nombre completo del estudiante';
COMMENT ON COLUMN ESTUDIANTE.correo IS 'Correo electrónico único del estudiante';
COMMENT ON COLUMN ESTUDIANTE.activo IS 'Estado del estudiante: S=Activo, N=Inactivo';
COMMENT ON COLUMN ESTUDIANTE.fecha_creacion IS 'Fecha de creación del registro';
COMMENT ON COLUMN ESTUDIANTE.fecha_modificacion IS 'Fecha de última modificación';

-- =====================================================
-- BLOQUE 2 DE COMANDOS SQL: ASISTENCIA
-- =====================================================
CREATE TABLE ASISTENCIA (
    id_asist NUMBER NOT NULL,
    id_est NUMBER NOT NULL,
    fecha_asist DATE NOT NULL,
    estado VARCHAR2(10) NOT NULL,
    observacion VARCHAR2(200),
    fecha_creacion DATE DEFAULT SYSDATE,
    fecha_modificacion DATE DEFAULT SYSDATE,
    CONSTRAINT pk_asistencia PRIMARY KEY (id_asist),
    CONSTRAINT fk_asistencia_estudiante FOREIGN KEY (id_est) REFERENCES ESTUDIANTE(id_est),
    CONSTRAINT ck_asistencia_estado CHECK (estado IN ('PRESENTE', 'AUSENTE', 'TARDE')),
    CONSTRAINT uk_asistencia_estudiante_fecha UNIQUE (id_est, fecha_asist)
);

-- SUBBLOQUE 2.1 DE COMANDOS SQL: Comentarios para la tabla ASISTENCIA
COMMENT ON TABLE ASISTENCIA IS 'Tabla que registra la asistencia diaria de los estudiantes';
COMMENT ON COLUMN ASISTENCIA.id_asist IS 'Identificador único de la asistencia (PK)';
COMMENT ON COLUMN ASISTENCIA.id_est IS 'Referencia al estudiante (FK)';
COMMENT ON COLUMN ASISTENCIA.fecha_asist IS 'Fecha de la asistencia';
COMMENT ON COLUMN ASISTENCIA.estado IS 'Estado de asistencia: PRESENTE, AUSENTE, TARDE';
COMMENT ON COLUMN ASISTENCIA.observacion IS 'Comentario opcional sobre la asistencia';
COMMENT ON COLUMN ASISTENCIA.fecha_creacion IS 'Fecha de creación del registro';
COMMENT ON COLUMN ASISTENCIA.fecha_modificacion IS 'Fecha de última modificación';

-- =====================================================
-- BLOQUE 3 DE COMANDOS SQL: Índices para optimización
-- =====================================================

-- SUBBLOQUE 3.1 DE COMANDOS SQL: Índice para búsquedas por fecha de asistencia
CREATE INDEX idx_asistencia_fecha ON ASISTENCIA(fecha_asist);

-- SUBBLOQUE 3.2 DE COMANDOS SQL: Índice para búsquedas por estado de asistencia
CREATE INDEX idx_asistencia_estado ON ASISTENCIA(estado);

-- SUBBLOQUE 3.3 DE COMANDOS SQL: Índice para búsquedas por estudiante activo
CREATE INDEX idx_estudiante_activo ON ESTUDIANTE(activo);

-- =====================================================
-- BLOQUE 4 DE COMANDOS SQL: Triggers para auditoría
-- =====================================================

-- SUBBLOQUE 4.1 DE COMANDOS SQL: Trigger para manejar fechas de creación y modificación en ESTUDIANTE
CREATE OR REPLACE TRIGGER trg_estudiante_fechas
BEFORE INSERT OR UPDATE ON ESTUDIANTE
FOR EACH ROW
BEGIN
    IF INSERTING THEN
        :NEW.fecha_creacion := SYSDATE;
        :NEW.fecha_modificacion := SYSDATE;
    ELSIF UPDATING THEN
        :NEW.fecha_modificacion := SYSDATE;
        :NEW.fecha_creacion := :OLD.fecha_creacion;
    END IF;
END;
/

-- SUBBLOQUE 4.2 DE COMANDOS SQL: Trigger para manejar fechas de creación y modificación en ASISTENCIA
CREATE OR REPLACE TRIGGER trg_asistencia_fechas
BEFORE INSERT OR UPDATE ON ASISTENCIA
FOR EACH ROW
BEGIN
    IF INSERTING THEN
        :NEW.fecha_creacion := SYSDATE;
        :NEW.fecha_modificacion := SYSDATE;
    ELSIF UPDATING THEN
        :NEW.fecha_modificacion := SYSDATE;
        :NEW.fecha_creacion := :OLD.fecha_creacion;
    END IF;
END;
/

-- =====================================================
-- BLOQUE 5 DE COMANDOS SQL: Validaciones adicionales con triggers
-- =====================================================

-- SUBBLOQUE 5.1 DE COMANDOS SQL: Trigger para validar asistencia duplicada con mensaje personalizado
CREATE OR REPLACE TRIGGER trg_asistencia_validar_duplicado
BEFORE INSERT OR UPDATE ON ASISTENCIA
FOR EACH ROW
DECLARE
    v_count NUMBER;
    v_nombre_estudiante ESTUDIANTE.nombre%TYPE;
BEGIN
    SELECT COUNT(*)
    INTO v_count
    FROM ASISTENCIA
    WHERE id_est = :NEW.id_est
    AND TRUNC(fecha_asist) = TRUNC(:NEW.fecha_asist)
    AND (
        (:NEW.id_asist IS NULL AND id_asist IS NOT NULL)
        OR
        (:NEW.id_asist IS NOT NULL AND id_asist != :NEW.id_asist)
    );

    IF v_count > 0 THEN
        SELECT nombre
        INTO v_nombre_estudiante
        FROM ESTUDIANTE
        WHERE id_est = :NEW.id_est;

        RAISE_APPLICATION_ERROR(-20001, 'El estudiante ' || v_nombre_estudiante || ' ya fue registrado para el día de hoy.');
    END IF;
END;
/

-- SUBBLOQUE 5.2 DE COMANDOS SQL: Trigger para validar que no se registre asistencia en fecha futura
CREATE OR REPLACE TRIGGER trg_asistencia_fecha_futura
    BEFORE INSERT OR UPDATE ON ASISTENCIA
    FOR EACH ROW
BEGIN
    IF :NEW.fecha_asist > TRUNC(SYSDATE) THEN
        RAISE_APPLICATION_ERROR(-20002, 'No se puede registrar asistencia en fecha futura');
    END IF;
END;
/

-- SUBBLOQUE 5.3 DE COMANDOS SQL: Trigger para validar correo único y campos obligatorios en ESTUDIANTE
CREATE OR REPLACE TRIGGER trg_estudiante_correo_unico
BEFORE INSERT OR UPDATE ON ESTUDIANTE
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    IF :NEW.correo IS NULL OR TRIM(:NEW.correo) = '' THEN
        RAISE_APPLICATION_ERROR(-20003, 'El correo electrónico es obligatorio');
    END IF;
    
    IF :NEW.nombre IS NULL OR TRIM(:NEW.nombre) = '' THEN
        RAISE_APPLICATION_ERROR(-20004, 'El nombre del estudiante es obligatorio');
    END IF;
    
    SELECT COUNT(*)
    INTO v_count
    FROM ESTUDIANTE
    WHERE UPPER(correo) = UPPER(:NEW.correo)
    AND (:NEW.id_est IS NULL OR id_est != :NEW.id_est);
    
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20005, 'Ya existe un estudiante con este correo electrónico: ' || :NEW.correo);
    END IF;
    
    IF :NEW.correo NOT LIKE '%@%.%' THEN
        RAISE_APPLICATION_ERROR(-20006, 'El formato del correo electrónico no es válido');
    END IF;
    
    IF :NEW.activo NOT IN ('S', 'N') THEN
        RAISE_APPLICATION_ERROR(-20007, 'El estado del estudiante debe ser S (Activo) o N (Inactivo)');
    END IF;
END;
/

-- =====================================================
-- BLOQUE 6 DE COMANDOS SQL: Vistas para facilitar consultas
-- =====================================================

-- SUBBLOQUE 6.1 DE COMANDOS SQL: Vista para reporte de asistencias con información del estudiante
CREATE OR REPLACE VIEW vw_asistencias_completa AS
SELECT 
    a.id_asist,
    e.nombre AS estudiante,
    e.correo,
    a.fecha_asist,
    a.estado,
    a.observacion,
    a.fecha_creacion,
    a.fecha_modificacion
FROM ASISTENCIA a
INNER JOIN ESTUDIANTE e ON a.id_est = e.id_est
WHERE e.activo = 'S'
ORDER BY a.fecha_asist DESC, e.nombre;

-- SUBBLOQUE 6.2 DE COMANDOS SQL: Vista para estadísticas de asistencia por estudiante
CREATE OR REPLACE VIEW vw_estadisticas_asistencia AS
SELECT 
    e.id_est,
    e.nombre,
    e.correo,
    COUNT(a.id_asist) AS total_registros,
    COUNT(CASE WHEN a.estado = 'PRESENTE' THEN 1 END) AS total_presente,
    COUNT(CASE WHEN a.estado = 'AUSENTE' THEN 1 END) AS total_ausente,
    COUNT(CASE WHEN a.estado = 'TARDE' THEN 1 END) AS total_tarde,
    ROUND(
        COUNT(CASE WHEN a.estado = 'PRESENTE' THEN 1 END) * 100.0 / 
        NULLIF(COUNT(a.id_asist), 0), 2
    ) AS porcentaje_asistencia
FROM ESTUDIANTE e
LEFT JOIN ASISTENCIA a ON e.id_est = a.id_est
WHERE e.activo = 'S'
GROUP BY e.id_est, e.nombre, e.correo
ORDER BY e.nombre;

-- =====================================================
-- Mensaje de confirmación
-- =====================================================
PROMPT =====================================================
PROMPT Tablas creadas exitosamente:
PROMPT - ESTUDIANTE
PROMPT - ASISTENCIA
PROMPT 
PROMPT Elementos adicionales creados:
PROMPT - Triggers de auditoría (fechas automáticas)
PROMPT - Triggers de validación (duplicados, fechas futuras, correos únicos)
PROMPT - Triggers de mensajes de éxito
PROMPT - Índices de optimización
PROMPT - Vistas para reportes
PROMPT =====================================================
