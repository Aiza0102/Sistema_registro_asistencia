# Sistema de Registro de Asistencia Estudiantil

## Información del Proyecto

**Desarrollado por:** ISAAC DANIEL CASTELLAR USTA  
**Email:** icastellar@utb.edu.co  
**Fecha:** Octubre 2024  
**Versión:** 1.0  
**Tecnología:** Oracle APEX

## Descripción del Proyecto

Sistema desarrollado en Oracle APEX para el registro y consulta de asistencia diaria de estudiantes universitarios. Permite a los docentes registrar la asistencia de sus estudiantes (presente, ausente o tarde) y consultar los registros históricos con filtros por fecha y estado.

## Tecnologías Utilizadas

- **Oracle APEX** - Plataforma de desarrollo de aplicaciones
- **Oracle Database** - Base de datos relacional
- **SQL** - Lenguaje de consulta estructurada
- **PL/SQL** - Lenguaje de programación procedural

## Estructura del Proyecto

```
Registro de Asistencia Estudiantil/
├── database/
│   ├── 01_create_tables.sql
│   ├── 02_insert_test_data.sql
│   └── 03_create_sequences.sql
├── apex/
│   ├── Sistema_Registro_Asistencia.sql
│   └── apex_objects/
├── documentation/
│   ├── installation_guide.md
│   ├── technical_documentation.md
│   ├── validations.md
│   └── project_summary.md
└── README.md
```

## Características Principales

### 1. Gestión de Estudiantes

- Registro de estudiantes con información básica
- Validación de correo electrónico único
- Control de estado activo/inactivo

### 2. Registro de Asistencia

- Registro diario de asistencia por estudiante
- Estados: PRESENTE, AUSENTE, TARDE
- Validación de no duplicación por fecha
- Campo de observaciones opcional

### 3. Reportes y Consultas

- Reporte interactivo de asistencias
- Filtros por fecha y estado
- Ordenamiento por fecha más reciente

## Instalación

### Prerrequisitos

- Oracle Database 11g o superior
- Oracle APEX 5.0 o superior
- Acceso a un workspace de Oracle APEX
- Permisos de DBA o usuario con privilegios para crear tablas

### Pasos de Instalación

#### Opción 1: Oracle APEX SQL Commands (Recomendado)

1. **Crear las tablas en Oracle APEX:**

   - Acceder a SQL Workshop > SQL Commands
   - Ejecutar `database/01_create_tables_apex.sql` (bloque por bloque)
   - Ejecutar `database/03_create_sequences_apex.sql` (bloque por bloque)

2. **Insertar datos de prueba:**

   - Ejecutar `database/02_insert_test_data_apex.sql` (bloque por bloque)

3. **Importar aplicación APEX:**
   - Acceder a Oracle APEX
   - Ir a App Builder > Import
   - Seleccionar "Application" > "SQL Script"
   - Cargar el archivo `apex/Sistema_Registro_Asistencia.sql`
   - Configurar workspace y esquema
   - Ejecutar importación

#### Opción 2: SQL\*Plus o Entorno SQL Completo

1. **Crear las tablas en Oracle Database:**

   ```sql
   -- Conectar a la base de datos como usuario con privilegios
   @database/01_create_tables.sql
   @database/03_create_sequences.sql
   ```

2. **Insertar datos de prueba:**

   ```sql
   @database/02_insert_test_data.sql
   ```

3. **Importar aplicación APEX:**
   - Acceder a Oracle APEX
   - Ir a App Builder > Import
   - Seleccionar "Application" > "SQL Script"
   - Cargar el archivo `apex/Sistema_Registro_Asistencia.sql`
   - Configurar workspace y esquema
   - Ejecutar importación

### Configurar la aplicación

- Verificar que las tablas estén creadas
- Configurar la conexión a la base de datos
- Probar todas las funcionalidades
- Configurar tema y estilos según preferencias

### Verificación de Instalación

1. **Verificar tablas creadas:**

   ```sql
   SELECT table_name FROM user_tables WHERE table_name IN ('ESTUDIANTE', 'ASISTENCIA');
   ```

2. **Verificar datos de prueba:**

   ```sql
   SELECT COUNT(*) FROM ESTUDIANTE;
   SELECT COUNT(*) FROM ASISTENCIA;
   ```

3. **Probar funcionalidades:**
   - Acceder a la aplicación APEX
   - Navegar por las 3 páginas
   - Probar registro de asistencia
   - Probar gestión de estudiantes
   - Verificar filtros y reportes

## Validaciones Implementadas

### **Validaciones de Base de Datos (Triggers):**

- **Correo único:** No se permite duplicar correos electrónicos
- **Asistencia única por día:** Un estudiante no puede tener múltiples registros el mismo día
- **Fecha no futura:** No se permite registrar asistencias en fechas futuras
- **Campos obligatorios:** Validación de campos requeridos (nombre, correo)
- **Formato de correo:** Validación de formato de correo electrónico
- **Estado válido:** Solo se permiten valores S (Activo) o N (Inactivo)
- **Fechas automáticas:** Triggers para fecha_creacion y fecha_modificacion
- **Mensajes de éxito:** Triggers que muestran confirmaciones al crear/actualizar

### **Validaciones de Aplicación:**

- **Estudiantes activos:** Solo se muestran estudiantes activos en las listas
- **Formularios validados:** Validaciones en tiempo real en APEX
- **Navegación controlada:** Menús y botones configurados correctamente

## Documentación

- **`documentation/installation_guide.md`** - Guía completa de instalación paso a paso
- **`documentation/apex_manual_setup.md`** - Guía detallada para crear la aplicación APEX manualmente
- **`documentation/technical_documentation.md`** - Documentación técnica detallada del sistema
- **`documentation/validations.md`** - Documentación completa de todas las validaciones
- **`documentation/project_summary.md`** - Resumen ejecutivo del proyecto

## Páginas de la Aplicación

1. **Página 1 - Home**

   - Página principal de la aplicación

2. **Página 2 - Registro de Asistencia**

   - Formulario de registro individual
   - Validaciones en tiempo real

3. **Página 3 - Gestión de Estudiantes**

   - CRUD completo de estudiantes
   - Validaciones de integridad

4. **Página 4 - Registro Masivo de Asistencia**

   - Interactive Grid para registro masivo
   - Optimizado para grandes cantidades de estudiantes

5. **Página 5 - Reporte de Asistencias**

   - Interactive Report con filtros
   - Botón para nueva asistencia

6. **Página 6 - Reporte de Estudiantes**

   - Interactive Report de todos los estudiantes
   - Botón para crear nuevo estudiante

7. **Página 7 - Actualizar Estudiante**
   - Formulario para actualizar información de estudiantes
   - Selección de estudiante y autollenado de campos

## Autor

**Nombre del Candidato:** ISAAC DANIEL CASTELLAR USTA
**Fecha:** Octubre 2024
**Versión:** 1.0

## Contacto

Para consultas sobre este proyecto, contactar a: icastellar@utb.edu.co
