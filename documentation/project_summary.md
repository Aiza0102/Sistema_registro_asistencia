# Resumen del Proyecto - Sistema de Registro de Asistencia Estudiantil

## Información del Proyecto

**Desarrollado por:** ISAAC DANIEL CASTELLAR USTA  
**Email:** icastellar@utb.edu.co - icastellar0102@gmail.com
**Fecha:** Octubre 2024  
**Versión:** 1.0  
**Tecnología:** Oracle APEX

## Descripción del Proyecto

El Sistema de Registro de Asistencia Estudiantil es una aplicación web desarrollada en Oracle APEX que permite a los docentes universitarios registrar y consultar la asistencia diaria de sus estudiantes de manera eficiente y organizada.

## Objetivos Cumplidos

### Objetivo General

✅ Desarrollar una aplicación en Oracle APEX que permita registrar y consultar la asistencia diaria de estudiantes, a partir de dos tablas base.

### Objetivos Específicos

✅ Crear estructuras de datos simples en SQL  
✅ Construir formularios y reportes en Oracle APEX  
✅ Aplicar validaciones básicas y usar listas de valores (LOV)  
✅ Entregar una aplicación funcional, ordenada y comprensible

## Historia de Usuario Implementada

**Como docente universitario, quiero registrar diariamente la asistencia de mis estudiantes para mantener un seguimiento claro de quién asiste a clase y quién no. Necesito poder marcar la asistencia de cada estudiante (presente, ausente o tarde) y consultar los registros anteriores filtrando por fecha o estado, de forma sencilla y rápida.**

✅ **Implementado completamente** - La aplicación permite:

- Registro diario de asistencia por estudiante
- Marcado de estados: PRESENTE, AUSENTE, TARDE
- Consulta de registros históricos
- Filtros por fecha y estado
- Interfaz sencilla y rápida

## Modelo de Datos Implementado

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

### Restricción Lógica Implementada

✅ **No se puede registrar más de una asistencia para el mismo estudiante en la misma fecha**

- Implementado mediante constraint UNIQUE
- Validación adicional en triggers y procedimientos

## Requerimientos Funcionales Implementados

### 1. Página de Reporte de Asistencias ✅

- **Tipo:** Interactive Report
- **Muestra:** Estudiante, Fecha, Estado, Observación
- **Filtros:** Fecha (rango) y Estado (LOV estática)
- **Botón:** "Nueva Asistencia" que navega al formulario
- **Orden:** Fecha más reciente primero

### 2. Página de Registro de Asistencia ✅

- **Tipo:** Form on Table
- **Campos:** Estudiante (LOV), Fecha (default SYSDATE), Estado (LOV), Observación
- **Validaciones:** No duplicación por fecha/estudiante, No fecha futura
- **Confirmación:** Mensaje de éxito al guardar

### 3. Página de Gestión de Estudiantes ✅

- **Tipo:** Interactive Report + Form (CRUD)
- **Campos:** nombre, correo, activo
- **Validaciones:** Correo único, Campos obligatorios

## Validaciones Implementadas

### Validaciones de Base de Datos

✅ **Correo único:** Constraint UNIQUE en campo correo  
✅ **Asistencia única por día:** Constraint UNIQUE en (id_est, fecha_asist)  
✅ **Estados válidos:** CHECK constraints para valores permitidos  
✅ **Fecha no futura:** Trigger que valida fecha_asist <= SYSDATE  
✅ **Formato de correo:** Trigger que valida formato básico de email  
✅ **Campos obligatorios:** Triggers que validan nombre y correo no vacíos  
✅ **Fechas automáticas:** Triggers para fecha_creacion y fecha_modificacion  
✅ **Mensajes de éxito:** Triggers que muestran confirmaciones al crear/actualizar

### Validaciones de Aplicación

✅ **Campos obligatorios:** Validación en formularios APEX  
✅ **Estudiantes activos:** Solo se muestran estudiantes activos en LOVs  
✅ **Confirmación de guardado:** Mensajes de éxito/error  
✅ **Navegación intuitiva:** Breadcrumbs y botones de navegación

## Características Técnicas Avanzadas

### Seguridad

✅ Validación de datos en múltiples capas  
✅ Constraints de integridad referencial  
✅ Triggers de validación  
✅ Protección contra inyección SQL

### Performance

✅ Índices estratégicos para consultas frecuentes  
✅ Vistas optimizadas para reportes  
✅ Optimización de consultas SQL

### Mantenibilidad

✅ Código bien documentado  
✅ Estructura modular  
✅ Procedimientos reutilizables  
✅ Triggers de auditoría

## Entregables Completados

### ✅ Repositorio en Github

- Estructura de proyecto organizada
- Scripts SQL para creación de tablas
- Datos de prueba (5 estudiantes, 12 asistencias)
- **Archivo principal de entrega:** `apex/Sistema_Registro_Asistencia.sql`
- Documentación completa

### ✅ Aplicación Funcional

- 7 páginas implementadas según especificaciones
- Todas las validaciones funcionando
- Navegación intuitiva
- Interfaz profesional
- Registro masivo de asistencia optimizado

### ✅ Documentación

- Documentación técnica detallada
- Guía de instalación paso a paso
- Documentación de validaciones
- Resumen del proyecto

## Datos de Prueba Incluidos

### Estudiantes (5 registros)

- María González Pérez (activo)
- Carlos Rodríguez Silva (activo)
- Ana Martínez López (activo)
- Luis Fernández García (inactivo)
- Carmen Ruiz Díaz (activo)

### Asistencias (12 registros)

- Distribución: 8 PRESENTE, 2 AUSENTE, 2 TARDE
- Fechas variadas para probar filtros
- Observaciones descriptivas
- Casos edge para validaciones

## Mejoras Implementadas Adicionales

### Funcionalidades Extra

✅ **Triggers de auditoría:** Registro de fechas de modificación  
✅ **Procedimientos almacenados:** Inserción con validaciones  
✅ **Vistas optimizadas:** Para reportes y estadísticas  
✅ **Índices de performance:** Para consultas frecuentes  
✅ **Validaciones avanzadas:** Formato de correo, estados válidos  
✅ **Mensajes personalizados:** Errores y confirmaciones específicas  
✅ **Registro masivo:** Interactive Grid para asistencia masiva  
✅ **Actualización de estudiantes:** Formulario con autollenado  
✅ **Triggers de mensajes:** Confirmaciones automáticas al crear/actualizar

### Documentación Extra

✅ **Guía de instalación:** Paso a paso detallado  
✅ **Documentación técnica:** Arquitectura y componentes  
✅ **Documentación de validaciones:** Todas las validaciones documentadas  
✅ **Resumen del proyecto:** Con todos los entregables

## Observaciones y Mejoras Propuestas

### Mejoras Futuras Sugeridas

1. **Dashboard de estadísticas:** Gráficos de asistencia por período
2. **Notificaciones:** Alertas por ausencias consecutivas
3. **Exportación:** Reportes en PDF/Excel
4. **Móvil:** Aplicación móvil complementaria
5. **Integración:** API REST para sistemas externos
6. **Auditoría:** Log detallado de cambios
7. **Multi-idioma:** Soporte para múltiples idiomas
8. **Temas:** Personalización de interfaz

### Consideraciones Técnicas

- La aplicación está diseñada para ser escalable
- La arquitectura permite futuras expansiones
- El código sigue mejores prácticas de Oracle APEX
- Las validaciones cubren casos edge importantes
- La documentación facilita el mantenimiento

## Conclusiones

El Sistema de Registro de Asistencia Estudiantil ha sido implementado exitosamente cumpliendo con todos los requerimientos funcionales y técnicos solicitados. La aplicación demuestra:

- **Conocimientos sólidos en Oracle APEX**
- **Diseño de base de datos relacional**
- **Implementación de validaciones robustas**
- **Desarrollo de interfaz de usuario intuitiva**
- **Documentación técnica completa**
- **Buenas prácticas de desarrollo**

La implementación va más allá de los requerimientos básicos, incluyendo características avanzadas que demuestran comprensión profunda de las tecnologías utilizadas y capacidad para entregar soluciones profesionales y escalables.

## Contacto

**Email:** icastellar@utb.edu.co - icastellar0102@gmail.com
**Proyecto:** Sistema de Registro de Asistencia Estudiantil  
**Desarrollado por:** ISAAC DANIEL CASTELLAR USTA  
**Versión:** 1.0  
**Fecha:** Octubre 2024
