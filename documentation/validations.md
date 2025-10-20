# Documentación de Validaciones - Sistema de Registro de Asistencia Estudiantil

## Información del Proyecto

**Desarrollado por:** ISAAC DANIEL CASTELLAR USTA  
**Email:** icastellar@utb.edu.co - icastellar0102@gmail.com
**Fecha:** Octubre 2024

## Resumen de Validaciones Implementadas

Este documento detalla todas las validaciones implementadas en el sistema, tanto a nivel de base de datos como de aplicación APEX.

## Validaciones de Base de Datos

### 1. Constraints de Integridad

#### Tabla ESTUDIANTE

```sql
-- Clave primaria
CONSTRAINT pk_estudiante PRIMARY KEY (id_est)

-- Correo único
CONSTRAINT uk_estudiante_correo UNIQUE (correo)

-- Estado válido
CONSTRAINT ck_estudiante_activo CHECK (activo IN ('S', 'N'))

-- Campos obligatorios
id_est NUMBER NOT NULL
nombre VARCHAR2(100) NOT NULL
correo VARCHAR2(120) NOT NULL
activo CHAR(1) DEFAULT 'S' NOT NULL
```

#### Tabla ASISTENCIA

```sql
-- Clave primaria
CONSTRAINT pk_asistencia PRIMARY KEY (id_asist)

-- Foreign key a ESTUDIANTE
CONSTRAINT fk_asistencia_estudiante FOREIGN KEY (id_est) REFERENCES ESTUDIANTE(id_est)

-- Estado válido
CONSTRAINT ck_asistencia_estado CHECK (estado IN ('PRESENTE', 'AUSENTE', 'TARDE'))

-- Un estudiante por fecha (restricción lógica principal)
CONSTRAINT uk_asistencia_estudiante_fecha UNIQUE (id_est, fecha_asist)

-- Campos obligatorios
id_asist NUMBER NOT NULL
id_est NUMBER NOT NULL
fecha_asist DATE NOT NULL
estado VARCHAR2(10) NOT NULL
```

### 2. Triggers de Validación

#### Trigger: Validación de Asistencia Duplicada

```sql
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
```

**Propósito:** Previene asistencia duplicada con mensaje personalizado.

#### Trigger: Validación de Fecha Futura

```sql
CREATE OR REPLACE TRIGGER trg_asistencia_fecha_futura
    BEFORE INSERT OR UPDATE ON ASISTENCIA
    FOR EACH ROW
BEGIN
    IF :NEW.fecha_asist > TRUNC(SYSDATE) THEN
        RAISE_APPLICATION_ERROR(-20002, 'No se puede registrar asistencia en fecha futura');
    END IF;
END;
```

**Propósito:** Previene el registro de asistencias en fechas futuras.

#### Trigger: Validación Completa de Estudiante

```sql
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
```

**Propósito:** Validación completa de estudiante (correo único, campos obligatorios, formato, estado).

### 3. Procedimientos con Validaciones

#### Procedimiento: Inserción de Estudiante

```sql
CREATE OR REPLACE PROCEDURE sp_insertar_estudiante(
    p_nombre IN VARCHAR2,
    p_correo IN VARCHAR2,
    p_activo IN CHAR DEFAULT 'S',
    p_id_est OUT NUMBER
)
```

**Validaciones incluidas:**

- Nombre no vacío
- Correo no vacío
- Correo único (verificación previa)
- Estado válido (S o N)

#### Procedimiento: Inserción de Asistencia

```sql
CREATE OR REPLACE PROCEDURE sp_insertar_asistencia(
    p_id_est IN NUMBER,
    p_fecha_asist IN DATE,
    p_estado IN VARCHAR2,
    p_observacion IN VARCHAR2 DEFAULT NULL,
    p_id_asist OUT NUMBER
)
```

**Validaciones incluidas:**

- Estudiante existe y está activo
- No existe asistencia previa para la misma fecha
- Fecha no es futura
- Estado válido

## Validaciones de Aplicación APEX

### 1. Página de Registro de Asistencia

#### Validaciones de Formulario

- **Estudiante:** Campo obligatorio, LOV solo con estudiantes activos
- **Fecha:** Campo obligatorio, default SYSDATE, no permite fechas futuras
- **Estado:** Campo obligatorio, LOV con valores PRESENTE/AUSENTE/TARDE
- **Observación:** Campo opcional, máximo 200 caracteres

#### Validaciones de Proceso

- **Duplicación:** Verificación de asistencia existente para el mismo estudiante y fecha
- **Confirmación:** Mensaje de éxito al guardar correctamente
- **Error:** Mensajes de error específicos para cada validación

### 2. Página de Gestión de Estudiantes

#### Validaciones de Formulario

- **Nombre:** Campo obligatorio, máximo 100 caracteres
- **Correo:** Campo obligatorio, formato de email, único en sistema
- **Activo:** Campo obligatorio, valores S/N

#### Validaciones de Proceso

- **Correo único:** Verificación antes de insertar/actualizar
- **Campos obligatorios:** Validación de todos los campos requeridos
- **Confirmación:** Mensajes de éxito/error apropiados

### 3. Página de Reporte de Asistencias

#### Validaciones de Filtros

- **Rango de fechas:** Validación de formato y lógica de fechas
- **Estado:** LOV con valores válidos
- **Ordenamiento:** Orden predeterminado por fecha descendente

## Códigos de Error Personalizados

| Código | Descripción                                                            |
| ------ | ---------------------------------------------------------------------- |
| -20001 | El estudiante [nombre] ya fue registrado para el día de hoy            |
| -20002 | No se puede registrar asistencia en fecha futura                       |
| -20003 | El correo electrónico es obligatorio                                   |
| -20004 | El nombre del estudiante es obligatorio                                |
| -20005 | Ya existe un estudiante con este correo electrónico: [correo]          |
| -20006 | El formato del correo electrónico no es válido                         |
| -20007 | El estado del estudiante debe ser S (Activo) o N (Inactivo)            |
| -20008 | Ya existe un registro de asistencia para este estudiante en esta fecha |
| -20009 | No se puede registrar asistencia en fecha futura                       |
| -20010 | El estado debe ser PRESENTE, AUSENTE o TARDE                           |
| -20011 | El estudiante especificado no existe                                   |

## Validaciones de Interfaz de Usuario

### 1. Listas de Valores (LOV)

#### LOV de Estudiantes

- **Fuente:** Query que filtra solo estudiantes activos
- **Validación:** Solo muestra estudiantes con activo = 'S'
- **Ordenamiento:** Por nombre alfabético

#### LOV de Estados de Asistencia

- **Fuente:** Lista estática
- **Valores:** PRESENTE, AUSENTE, TARDE
- **Validación:** Solo permite valores predefinidos

### 2. Validaciones de Formulario

#### Campos de Texto

- **Longitud máxima:** Validación según definición de tabla
- **Caracteres especiales:** Sanitización de entrada
- **Espacios:** Trim automático de espacios en blanco

#### Campos de Fecha

- **Formato:** Validación de formato de fecha
- **Rango:** No permite fechas futuras para asistencias
- **Default:** SYSDATE para nuevas asistencias

## Validaciones de Navegación

### 1. Breadcrumbs

- Navegación clara entre páginas
- Indicación de página actual
- Enlaces funcionales

### 2. Botones de Acción

- **Nueva Asistencia:** Navegación desde reporte a formulario
- **Registro Masivo:** Navegación a Interactive Grid optimizado
- **Guardar:** Validación antes de envío
- **Cancelar:** Confirmación de pérdida de datos
- **Editar:** Verificación de permisos
- **Actualizar Estudiante:** Navegación con autollenado de campos

## Validaciones de Seguridad

### 1. Autenticación

- Acceso controlado por roles de APEX
- Sesiones seguras
- Timeout de sesión

### 2. Autorización

- Permisos por página
- Validación de acceso a datos
- Protección contra inyección SQL

## Triggers de Mensajes de Éxito

### 1. Triggers de Confirmación

#### Trigger: Mensaje de Éxito al Crear Asistencia

```sql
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
```

#### Trigger: Mensaje de Éxito al Crear Estudiante

```sql
CREATE OR REPLACE TRIGGER trg_estudiante_mensaje_exito
AFTER INSERT ON ESTUDIANTE
FOR EACH ROW
DECLARE
    v_mensaje VARCHAR2(200);
BEGIN
    v_mensaje := '✓ Estudiante ' || :NEW.nombre || ' (' || :NEW.correo || ') ha sido registrado exitosamente';
    DBMS_OUTPUT.PUT_LINE(v_mensaje);
END;
```

#### Trigger: Mensaje de Éxito al Actualizar Estudiante

```sql
CREATE OR REPLACE TRIGGER trg_estudiante_mensaje_actualizacion
AFTER UPDATE ON ESTUDIANTE
FOR EACH ROW
DECLARE
    v_mensaje VARCHAR2(200);
BEGIN
    v_mensaje := '✓ Estudiante ' || :NEW.nombre || ' ha sido actualizado exitosamente';
    DBMS_OUTPUT.PUT_LINE(v_mensaje);
END;
```

## Testing de Validaciones

### 1. Casos de Prueba

#### Validaciones de Estudiante

- ✅ Inserción con datos válidos
- ✅ Inserción con correo duplicado (debe fallar)
- ✅ Inserción con nombre vacío (debe fallar)
- ✅ Inserción con correo inválido (debe fallar)
- ✅ Actualización de estudiante existente

#### Validaciones de Asistencia

- ✅ Inserción con datos válidos
- ✅ Inserción con fecha futura (debe fallar)
- ✅ Inserción duplicada mismo día (debe fallar)
- ✅ Inserción con estudiante inactivo (debe fallar)
- ✅ Inserción con estado inválido (debe fallar)

### 2. Datos de Prueba

- 5 estudiantes (4 activos, 1 inactivo)
- 12 registros de asistencia
- Variedad de estados y fechas
- Casos edge para validaciones

## Monitoreo y Logging

### 1. Logs de Validación

- Registro de errores de validación
- Tracking de intentos de inserción
- Monitoreo de performance

### 2. Alertas

- Notificaciones de errores críticos
- Alertas de intentos de fraude
- Monitoreo de integridad de datos

## Mejoras Futuras en Validaciones

1. **Validación de correo avanzada:** Regex más complejo
2. **Validación de horarios:** Control de horarios de clase
3. **Validación de justificaciones:** Para ausencias
4. **Validación de límites:** Máximo de ausencias por período
5. **Validación de notificaciones:** Alertas automáticas
6. **Validación de exportación:** Formato de reportes
7. **Validación de backup:** Integridad de respaldos
8. **Validación de performance:** Optimización de consultas

## Conclusiones

Las validaciones implementadas cubren todos los aspectos críticos del sistema:

- **Integridad de datos:** Constraints y triggers
- **Validaciones de negocio:** Reglas específicas del dominio
- **Experiencia de usuario:** Validaciones en tiempo real
- **Seguridad:** Protección contra ataques comunes
- **Mantenibilidad:** Código bien documentado y testeable

El sistema garantiza la calidad y consistencia de los datos mientras proporciona una experiencia de usuario fluida y segura.
