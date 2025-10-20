# Documentación Técnica - Sistema de Registro de Asistencia Estudiantil

## Información del Proyecto

**Desarrollado por:** ISAAC DANIEL CASTELLAR USTA  
**Email:** icastellar@utb.edu.co - icastellar0102@gmail.com
**Fecha:** Octubre 2024  
**Versión:** 1.0  
**Tecnología:** Oracle APEX

## Descripción General

El Sistema de Registro de Asistencia Estudiantil es una aplicación web desarrollada en Oracle APEX que permite a los docentes universitarios registrar y consultar la asistencia diaria de sus estudiantes de manera eficiente y organizada.

## Arquitectura del Sistema

### Base de Datos

- **Motor:** Oracle Database
- **Esquema:** Dos tablas principales con relaciones bien definidas
- **Integridad:** Constraints, triggers y validaciones implementadas

### Aplicación Web

- **Plataforma:** Oracle APEX
- **Tipo:** Aplicación web responsiva
- **Páginas:** 7 páginas principales con funcionalidades específicas

## Estructura de la Base de Datos

### Tabla: ESTUDIANTE

```sql
CREATE TABLE ESTUDIANTE (
    id_est NUMBER NOT NULL,           -- PK, autoincremental
    nombre VARCHAR2(100) NOT NULL,    -- Nombre completo
    correo VARCHAR2(120) NOT NULL,    -- Correo único
    activo CHAR(1) DEFAULT 'S',       -- Estado S/N
    fecha_creacion DATE DEFAULT SYSDATE,
    fecha_modificacion DATE DEFAULT SYSDATE
);
```

**Constraints:**

- `pk_estudiante`: Clave primaria
- `uk_estudiante_correo`: Correo único
- `ck_estudiante_activo`: Estado válido (S/N)

### Tabla: ASISTENCIA

```sql
CREATE TABLE ASISTENCIA (
    id_asist NUMBER NOT NULL,         -- PK, autoincremental
    id_est NUMBER NOT NULL,           -- FK a ESTUDIANTE
    fecha_asist DATE NOT NULL,        -- Fecha de asistencia
    estado VARCHAR2(10) NOT NULL,     -- PRESENTE/AUSENTE/TARDE
    observacion VARCHAR2(200),        -- Comentario opcional
    fecha_creacion DATE DEFAULT SYSDATE,
    fecha_modificacion DATE DEFAULT SYSDATE
);
```

**Constraints:**

- `pk_asistencia`: Clave primaria
- `fk_asistencia_estudiante`: Foreign key a ESTUDIANTE
- `ck_asistencia_estado`: Estado válido
- `uk_asistencia_estudiante_fecha`: Un estudiante por fecha

## Estructura de la Aplicación APEX

### Página 1: Reporte de Asistencias

**Tipo:** Interactive Report  
**Funcionalidades:**

- Visualización de todas las asistencias registradas
- Filtros por fecha (rango) y estado
- Ordenamiento por fecha más reciente
- Botón "Nueva Asistencia" para navegación

**Campos mostrados:**

- Estudiante (nombre)
- Fecha de asistencia
- Estado (PRESENTE/AUSENTE/TARDE)
- Observación

### Página 2: Registro de Asistencia

**Tipo:** Form on Table  
**Funcionalidades:**

- Formulario para registrar nueva asistencia
- Lista de valores (LOV) para estudiantes activos
- Lista de valores (LOV) para estados
- Validaciones en tiempo real

**Campos del formulario:**

- Estudiante (LOV desde ESTUDIANTE donde ACTIVO = 'S')
- Fecha (default SYSDATE)
- Estado (LOV estática: PRESENTE/AUSENTE/TARDE)
- Observación (texto opcional)

### Página 3: Gestión de Estudiantes

**Tipo:** Interactive Report + Form (CRUD)  
**Funcionalidades:**

- Lista de todos los estudiantes
- Formulario para crear/editar estudiantes
- Validaciones de integridad
- Control de estado activo/inactivo

**Campos del formulario:**

- Nombre completo
- Correo electrónico
- Estado activo (S/N)

### Página 4: Registro Masivo de Asistencia

**Tipo:** Interactive Grid  
**Funcionalidades:**

- Registro masivo de asistencia para múltiples estudiantes
- Optimizado para grandes cantidades de estudiantes
- Validaciones en tiempo real
- Guardado por lotes

### Página 5: Reporte de Asistencias

**Tipo:** Interactive Report  
**Funcionalidades:**

- Reporte completo de asistencias
- Filtros por fecha y estado
- Navegación a registro masivo
- Ordenamiento por fecha más reciente

### Página 6: Reporte de Estudiantes

**Tipo:** Interactive Report  
**Funcionalidades:**

- Lista completa de estudiantes
- Filtros por estado activo/inactivo
- Navegación a formulario de actualización
- Botón para crear nuevo estudiante

### Página 7: Actualizar Estudiante

**Tipo:** Form  
**Funcionalidades:**

- Selección de estudiante desde dropdown
- Autollenado de campos al seleccionar
- Actualización de información
- Validaciones completas

## Validaciones Implementadas

### Validaciones de Base de Datos

1. **Correo único:** Constraint UNIQUE en campo correo
2. **Asistencia única por día:** Constraint UNIQUE en (id_est, fecha_asist)
3. **Estados válidos:** CHECK constraints para valores permitidos
4. **Fecha no futura:** Trigger que valida fecha_asist <= SYSDATE
5. **Formato de correo:** Trigger que valida formato básico de email
6. **Campos obligatorios:** Triggers que validan nombre y correo no vacíos
7. **Fechas automáticas:** Triggers para fecha_creacion y fecha_modificacion
8. **Mensajes de éxito:** Triggers que muestran confirmaciones al crear/actualizar

### Validaciones de Aplicación

1. **Campos obligatorios:** Validación en formularios APEX
2. **Estudiantes activos:** Solo se muestran estudiantes activos en LOVs
3. **Confirmación de guardado:** Mensajes de éxito/error
4. **Navegación intuitiva:** Breadcrumbs y botones de navegación

## Triggers y Procedimientos

### Triggers de Auditoría

- `trg_estudiante_fechas`: Maneja fechas de creación y modificación automáticamente
- `trg_asistencia_fechas`: Maneja fechas de creación y modificación automáticamente

### Triggers de Validación

- `trg_asistencia_validar_duplicado`: Valida asistencia duplicada con mensaje personalizado
- `trg_asistencia_fecha_futura`: Previene fechas futuras
- `trg_estudiante_correo_unico`: Valida correo único, campos obligatorios y formato

### Triggers de Mensajes

- `trg_asistencia_mensaje_exito`: Mensaje de éxito al crear asistencia
- `trg_estudiante_mensaje_exito`: Mensaje de éxito al crear estudiante
- `trg_estudiante_mensaje_actualizacion`: Mensaje de éxito al actualizar estudiante

### Procedimientos Almacenados

- `sp_insertar_estudiante`: Inserción con validaciones
- `sp_insertar_asistencia`: Inserción con validaciones
- `sp_actualizar_estudiante`: Actualización con validaciones completas

## Vistas y Consultas

### Vista Principal

- `vw_asistencias_completa`: Join entre ASISTENCIA y ESTUDIANTE

### Vista de Estadísticas

- `vw_estadisticas_asistencia`: Estadísticas por estudiante

## Índices de Optimización

- `idx_asistencia_fecha`: Búsquedas por fecha
- `idx_asistencia_estado`: Filtros por estado
- `idx_estudiante_activo`: Filtros por estudiantes activos

## Características Técnicas Avanzadas

### Seguridad

- Validación de datos en múltiples capas
- Constraints de integridad referencial
- Triggers de validación

### Performance

- Índices estratégicos para consultas frecuentes
- Vistas optimizadas para reportes
- Optimización de consultas SQL

### Mantenibilidad

- Código bien documentado
- Estructura modular
- Procedimientos reutilizables

## Consideraciones de Implementación

### Instalación

1. Ejecutar scripts SQL en orden secuencial
2. Importar aplicación APEX
3. Configurar conexión a base de datos
4. Probar funcionalidades

### Mantenimiento

- Monitoreo de performance
- Backup regular de datos
- Actualizaciones de seguridad
- Documentación actualizada

## Mejoras Futuras Propuestas

1. **Dashboard de estadísticas:** Gráficos de asistencia por período
2. **Notificaciones:** Alertas por ausencias consecutivas
3. **Exportación:** Reportes en PDF/Excel
4. **Móvil:** Aplicación móvil complementaria
5. **Integración:** API REST para sistemas externos
6. **Auditoría:** Log detallado de cambios
7. **Multi-idioma:** Soporte para múltiples idiomas
8. **Temas:** Personalización de interfaz

## Conclusiones

El sistema implementado cumple con todos los requerimientos funcionales solicitados, proporcionando una solución robusta y escalable para el registro de asistencia estudiantil. La arquitectura diseñada permite futuras expansiones y mejoras, manteniendo la simplicidad y usabilidad requeridas para el nivel junior.

La implementación demuestra conocimientos sólidos en:

- Diseño de base de datos relacional
- Desarrollo en Oracle APEX
- Validaciones y constraints
- Triggers y procedimientos almacenados
- Optimización de consultas
- Buenas prácticas de desarrollo
