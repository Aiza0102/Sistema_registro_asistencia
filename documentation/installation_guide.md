# Guía de Instalación - Sistema de Registro de Asistencia Estudiantil

## Información del Proyecto

**Nombre del Candidato:** ISAAC DANIEL CASTELLAR USTA  
**Workspace:** aiza0102  
**Correo:** icastellar@utb.edu.co - icastellar0102@gmail.com
**Fecha:** Octubre 2024

## 🎯 Objetivo

Esta guía proporciona instrucciones paso a paso para instalar y configurar el Sistema de Registro de Asistencia Estudiantil en Oracle APEX.

## 📋 Prerrequisitos

- Oracle Database 11g o superior
- Oracle APEX 5.0 o superior
- Acceso a un workspace de Oracle APEX
- Permisos de DBA o usuario con privilegios para crear tablas
- Navegador web (Chrome, Firefox, Safari, Edge)

## 🚀 Instalación Paso a Paso

### Paso 1: Acceder a Oracle APEX

1. **Abrir navegador web**
2. **Ir a:** https://oracleapex.com/ords/
3. **Hacer clic en "Sign In"**
4. **Ingresar credenciales:**
   - **Workspace:** [Workspace]
   - **Username:** [Username]
   - **Password:** [Password]

### Paso 2: Crear Base de Datos

#### 2.1 Acceder a SQL Workshop

1. En el dashboard, buscar **"SQL Workshop"**
2. Hacer clic en **"SQL Commands"**

#### 2.2 Ejecutar Scripts de Base de Datos

**IMPORTANTE:** Ejecutar cada bloque por separado para evitar errores ORA-00933

1. **Ejecutar creación de tablas:**

   - Abrir archivo `database/01_create_tables.sql`
   - Copiar y pegar **BLOQUE 1** (DROP TABLES)
   - Hacer clic en **"Run"**
   - **IMPORTANTE:** No puede continuar al siguiente bloque si no ha corrido un subbloque de algún bloque
   - Repetir con cada bloque del archivo

2. **Ejecutar secuencias y procedimientos:**

   - Abrir archivo `database/03_create_sequences.sql`
   - Copiar y pegar cada bloque por separado
   - Hacer clic en **"Run"** después de cada bloque

3. **Insertar datos de prueba:**
   - Abrir archivo `database/02_insert_test_data.sql`
   - Copiar y pegar cada bloque por separado
   - Hacer clic en **"Run"** después de cada bloque

#### 2.3 Verificar Instalación

```sql
-- Verificar tablas creadas
SELECT table_name FROM user_tables WHERE table_name IN ('ESTUDIANTE', 'ASISTENCIA');

-- Verificar datos insertados
SELECT COUNT(*) as total_estudiantes FROM ESTUDIANTE;
SELECT COUNT(*) as total_asistencias FROM ASISTENCIA;

-- Verificar secuencias
SELECT sequence_name FROM user_sequences WHERE sequence_name IN ('SEQ_ESTUDIANTE', 'SEQ_ASISTENCIA');
```

**Resultado esperado:**

- 2 tablas (ESTUDIANTE, ASISTENCIA)
- 5 estudiantes
- 12 asistencias
- 2 secuencias

### Paso 3: Importar Aplicación APEX

#### 3.1 Acceder a App Builder

1. En el dashboard, buscar **"App Builder"**
2. Hacer clic en **"Import"**

#### 3.2 Importar Archivo Principal

1. **Seleccionar:** "Application" > "SQL Script"
2. **Cargar archivo:** `apex/Sistema_Registro_Asistencia.sql`
3. **Configurar workspace y esquema**
4. **Hacer clic en "Next"**
5. **Revisar configuración y hacer clic en "Install Application"**

**NOTA:** Este es el archivo principal de entrega que contiene toda la aplicación APEX completa con todas las funcionalidades implementadas.

### Paso 4: Verificar Instalación

#### 4.1 Verificar Páginas de la Aplicación

La aplicación importada incluye las siguientes páginas:

1. **Página 1 - Home:** Página principal de la aplicación
2. **Página 2 - Registro de Asistencia:** Formulario de registro individual
3. **Página 3 - Gestión de Estudiantes:** CRUD completo de estudiantes
4. **Página 4 - Registro Masivo de Asistencia:** Interactive Grid optimizado
5. **Página 5 - Reporte de Asistencias:** Interactive Report con filtros
6. **Página 6 - Reporte de Estudiantes:** Lista completa de estudiantes
7. **Página 7 - Actualizar Estudiante:** Formulario con autollenado

#### 4.2 Verificar Funcionalidades

1. **Navegar por todas las páginas**
2. **Probar registro de asistencia individual**
3. **Probar registro masivo de asistencia**
4. **Probar gestión de estudiantes**
5. **Probar actualización de estudiantes**
6. **Verificar filtros en reportes**

#### 4.3 Verificar Validaciones

1. **Probar validaciones de asistencia:**

   - Intentar registrar asistencia duplicada
   - Intentar registrar asistencia en fecha futura
   - Verificar mensajes de error personalizados

2. **Probar validaciones de estudiante:**

   - Intentar crear estudiante con correo duplicado
   - Intentar crear estudiante con campos vacíos
   - Verificar mensajes de éxito al crear/actualizar

3. **Verificar triggers automáticos:**
   - Confirmar que se llenan fechas_creacion y fecha_modificacion
   - Verificar mensajes de éxito en consola

### Paso 5: Verificación Final

#### 5.1 Ejecutar Aplicación

1. **Hacer clic en "Run Application"**
2. **Probar todas las funcionalidades**

#### 5.2 Verificar Funcionamiento

- ✅ Se muestran 12 asistencias
- ✅ Se pueden filtrar por fecha y estado
- ✅ Se puede registrar nueva asistencia individual
- ✅ Se puede registrar asistencia masiva
- ✅ Se pueden gestionar estudiantes
- ✅ Se puede actualizar información de estudiantes
- ✅ Las validaciones funcionan correctamente
- ✅ Navegación fluida entre páginas
- ✅ Triggers automáticos funcionando
- ✅ Mensajes de éxito y error personalizados

## 🧪 Pruebas de Validación

### Casos que DEBEN fallar:

1. **Asistencia duplicada:** Mismo estudiante, misma fecha (mensaje personalizado con nombre)
2. **Fecha futura:** Fecha de mañana
3. **Correo duplicado:** Correo ya existente
4. **Campos vacíos:** Dejar campos obligatorios vacíos
5. **Formato de correo inválido:** Correo sin @ o dominio

### Casos que DEBEN funcionar:

1. **Asistencia nueva:** Estudiante diferente o fecha diferente
2. **Fecha actual/pasada:** Cualquier fecha hasta hoy
3. **Correo único:** Correo no existente
4. **Campos completos:** Todos los campos obligatorios
5. **Registro masivo:** Múltiples estudiantes en Interactive Grid
6. **Actualización de estudiantes:** Modificar información existente
7. **Mensajes de éxito:** Confirmaciones automáticas al crear/actualizar

## 🚨 Solución de Problemas

### Error: "ORA-00933: SQL command not properly ended"

**Solución:** Ejecutar cada bloque SQL por separado

### Error: "Table does not exist"

**Solución:** Verificar que se ejecutaron los scripts de base de datos

### Error: "No data displayed"

**Solución:** Verificar que se insertaron los datos de prueba

### Error: "Application not found"

**Solución:** Verificar que la aplicación se creó correctamente

## 📊 Datos de Prueba Incluidos

### Estudiantes (5 registros)

- María González Pérez (activo)
- Carlos Rodríguez Silva (activo)
- Ana Martínez López (activo)
- Luis Fernández García (inactivo)
- Carmen Ruiz Díaz (activo)

### Asistencias (12 registros)

- 8 PRESENTE
- 2 AUSENTE
- 2 TARDE
- Fechas variadas para probar filtros

## 📞 Contacto

**Email:** icastellar@utb.edu.co - icastellar0102@gmail.com
**Proyecto:** Sistema de Registro de Asistencia Estudiantil  
**Desarrollado por:** ISAAC DANIEL CASTELLAR USTA  
**Workspace:** aiza0102  
**Environment:** https://oracleapex.com/ords/

## 🎉 ¡Instalación Completada!

Una vez completados todos los pasos, tendrás:

- ✅ Sistema completamente funcional en Oracle APEX
- ✅ Todas las validaciones implementadas
- ✅ Aplicación lista para usar
- ✅ Datos de prueba para demostrar

**¡El sistema está listo para ser evaluado!**
