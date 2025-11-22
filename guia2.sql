-- ============================================================================
-- GUÍA COMPLETA AVANZADA: RELACIONES EN ERD (NOTACIÓN ORACLE) CON SQL
-- ============================================================================
-- La notación Oracle (Crow's Foot) usa símbolos para indicar cardinalidad:
-- 
-- SÍMBOLOS:
-- | = Uno y solo uno (obligatorio)
-- O = Cero o uno (opcional)
-- < = Muchos (cero o más)
--
-- COMBINACIONES:
-- |—|  = Uno a Uno (obligatorio ambos lados)
-- |—O  = Uno a Cero o Uno (opcional un lado)
-- |—<  = Uno a Muchos (obligatorio)
-- O—<  = Cero o Uno a Muchos (opcional)
-- <—<  = Muchos a Muchos
-- ============================================================================

-- ============================================================================
-- SECCIÓN 1: RELACIONES UNO A UNO (1:1)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- EJEMPLO 1.1: RELACIÓN 1:1 OBLIGATORIA EN AMBOS LADOS (|—|)
-- ----------------------------------------------------------------------------
-- Caso de uso: Cada persona tiene exactamente un registro de seguridad social
-- y cada registro pertenece a exactamente una persona.
-- La FK puede estar en cualquiera de las dos tablas.

CREATE TABLE persona (
    persona_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    apellido VARCHAR2(100) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    genero CHAR(1) CHECK (genero IN ('M', 'F', 'O'))
);

CREATE TABLE seguridad_social (
    ssn_id NUMBER PRIMARY KEY,
    numero_ssn VARCHAR2(11) NOT NULL UNIQUE,
    fecha_emision DATE NOT NULL,
    oficina_emisora VARCHAR2(100),
    persona_id NUMBER NOT NULL UNIQUE, -- UNIQUE + NOT NULL = 1:1 obligatorio
    CONSTRAINT fk_ssn_persona 
        FOREIGN KEY (persona_id) 
        REFERENCES persona(persona_id)
        ON DELETE RESTRICT -- No permite borrar persona con SSN activo
);

-- Datos de ejemplo
INSERT INTO persona VALUES (1, 'Juan', 'Pérez', DATE '1985-03-15', 'M');
INSERT INTO persona VALUES (2, 'María', 'González', DATE '1990-07-22', 'F');
INSERT INTO seguridad_social VALUES (100, '123-45-6789', DATE '2000-01-15', 'Oficina Central', 1);
INSERT INTO seguridad_social VALUES (101, '987-65-4321', DATE '2005-06-10', 'Oficina Norte', 2);

-- ----------------------------------------------------------------------------
-- EJEMPLO 1.2: RELACIÓN 1:1 OPCIONAL EN UN LADO (|—O)
-- ----------------------------------------------------------------------------
-- Caso de uso: Cada empleado puede tener asignado un espacio de parqueo,
-- pero un espacio siempre debe estar asignado a un empleado específico.

CREATE TABLE empleado (
    empleado_id NUMBER PRIMARY KEY,
    nombre_completo VARCHAR2(150) NOT NULL,
    fecha_contratacion DATE NOT NULL,
    salario NUMBER(10,2) NOT NULL
);

CREATE TABLE espacio_parqueo (
    espacio_id NUMBER PRIMARY KEY,
    numero_espacio VARCHAR2(10) NOT NULL UNIQUE,
    nivel VARCHAR2(20),
    tipo VARCHAR2(20) CHECK (tipo IN ('Regular', 'Ejecutivo', 'Discapacidad')),
    empleado_id NUMBER UNIQUE, -- UNIQUE sin NOT NULL = opcional
    CONSTRAINT fk_parqueo_empleado 
        FOREIGN KEY (empleado_id) 
        REFERENCES empleado(empleado_id)
        ON DELETE SET NULL -- Si se elimina empleado, espacio queda disponible
);

-- Datos de ejemplo
INSERT INTO empleado VALUES (1, 'Carlos Ramírez', DATE '2020-01-15', 50000);
INSERT INTO empleado VALUES (2, 'Ana Martínez', DATE '2019-06-01', 60000);
INSERT INTO empleado VALUES (3, 'Luis Torres', DATE '2021-03-10', 45000);

INSERT INTO espacio_parqueo VALUES (1, 'A-101', 'Nivel 1', 'Ejecutivo', 1);
INSERT INTO espacio_parqueo VALUES (2, 'A-102', 'Nivel 1', 'Regular', NULL); -- Disponible
INSERT INTO espacio_parqueo VALUES (3, 'B-205', 'Nivel 2', 'Regular', 2);

-- Consulta: Ver empleados con y sin parqueo
SELECT 
    e.empleado_id,
    e.nombre_completo,
    COALESCE(p.numero_espacio, 'Sin asignar') AS parqueo,
    p.tipo
FROM empleado e
LEFT JOIN espacio_parqueo p ON e.empleado_id = p.empleado_id
ORDER BY e.empleado_id;

-- ============================================================================
-- SECCIÓN 2: RELACIONES UNO A MUCHOS (1:N)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- EJEMPLO 2.1: RELACIÓN 1:N SIMPLE OBLIGATORIA (|—<)
-- ----------------------------------------------------------------------------
-- Caso de uso: Un departamento tiene muchos empleados, cada empleado 
-- pertenece obligatoriamente a un departamento.

CREATE TABLE departamento (
    departamento_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL UNIQUE,
    ubicacion VARCHAR2(100),
    presupuesto NUMBER(12,2),
    gerente_id NUMBER -- Se llenará después (relación circular)
);

CREATE TABLE empleado_dept (
    empleado_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    email VARCHAR2(100) UNIQUE,
    telefono VARCHAR2(15),
    salario NUMBER(10,2) NOT NULL,
    fecha_contratacion DATE NOT NULL,
    departamento_id NUMBER NOT NULL, -- NOT NULL = obligatorio
    CONSTRAINT fk_emp_departamento 
        FOREIGN KEY (departamento_id) 
        REFERENCES departamento(departamento_id)
);

-- Agregar FK para el gerente del departamento (relación circular)
ALTER TABLE departamento 
ADD CONSTRAINT fk_dept_gerente 
FOREIGN KEY (gerente_id) 
REFERENCES empleado_dept(empleado_id);

-- Datos de ejemplo
INSERT INTO departamento (departamento_id, nombre, ubicacion, presupuesto) 
VALUES (10, 'Recursos Humanos', 'Edificio A - Piso 3', 500000);

INSERT INTO departamento (departamento_id, nombre, ubicacion, presupuesto) 
VALUES (20, 'Tecnología', 'Edificio B - Piso 5', 1200000);

INSERT INTO departamento (departamento_id, nombre, ubicacion, presupuesto) 
VALUES (30, 'Ventas', 'Edificio A - Piso 1', 800000);

INSERT INTO empleado_dept VALUES (1, 'Roberto Sánchez', 'roberto@empresa.com', '555-0101', 75000, DATE '2018-01-15', 10);
INSERT INTO empleado_dept VALUES (2, 'Laura Díaz', 'laura@empresa.com', '555-0102', 65000, DATE '2019-03-20', 10);
INSERT INTO empleado_dept VALUES (3, 'Miguel Chen', 'miguel@empresa.com', '555-0103', 95000, DATE '2017-06-10', 20);
INSERT INTO empleado_dept VALUES (4, 'Sofia López', 'sofia@empresa.com', '555-0104', 88000, DATE '2018-09-05', 20);
INSERT INTO empleado_dept VALUES (5, 'Diego Vargas', 'diego@empresa.com', '555-0105', 70000, DATE '2020-02-14', 30);

-- Actualizar gerentes
UPDATE departamento SET gerente_id = 1 WHERE departamento_id = 10;
UPDATE departamento SET gerente_id = 3 WHERE departamento_id = 20;
UPDATE departamento SET gerente_id = 5 WHERE departamento_id = 30;

-- Consulta: Análisis por departamento
SELECT 
    d.nombre AS departamento,
    COUNT(e.empleado_id) AS total_empleados,
    TO_CHAR(AVG(e.salario), '$999,999.99') AS salario_promedio,
    TO_CHAR(SUM(e.salario), '$999,999.99') AS total_nomina,
    g.nombre AS gerente
FROM departamento d
LEFT JOIN empleado_dept e ON d.departamento_id = e.departamento_id
LEFT JOIN empleado_dept g ON d.gerente_id = g.empleado_id
GROUP BY d.departamento_id, d.nombre, g.nombre
ORDER BY d.nombre;

-- ----------------------------------------------------------------------------
-- EJEMPLO 2.2: RELACIÓN 1:N CON MÚLTIPLES NIVELES (CASCADA)
-- ----------------------------------------------------------------------------
-- Caso de uso: País > Estado/Provincia > Ciudad (jerarquía geográfica)

CREATE TABLE pais (
    pais_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL UNIQUE,
    codigo_iso CHAR(2) NOT NULL UNIQUE,
    continente VARCHAR2(50)
);

CREATE TABLE estado (
    estado_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    codigo VARCHAR2(10),
    pais_id NUMBER NOT NULL,
    CONSTRAINT fk_estado_pais 
        FOREIGN KEY (pais_id) 
        REFERENCES pais(pais_id)
        ON DELETE CASCADE, -- Si se borra país, se borran estados
    CONSTRAINT uk_estado_pais UNIQUE (nombre, pais_id)
);

CREATE TABLE ciudad (
    ciudad_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    poblacion NUMBER,
    estado_id NUMBER NOT NULL,
    CONSTRAINT fk_ciudad_estado 
        FOREIGN KEY (estado_id) 
        REFERENCES estado(estado_id)
        ON DELETE CASCADE, -- Si se borra estado, se borran ciudades
    CONSTRAINT uk_ciudad_estado UNIQUE (nombre, estado_id)
);

-- Datos de ejemplo
INSERT INTO pais VALUES (1, 'Colombia', 'CO', 'América del Sur');
INSERT INTO pais VALUES (2, 'México', 'MX', 'América del Norte');

INSERT INTO estado VALUES (1, 'Cundinamarca', 'CUN', 1);
INSERT INTO estado VALUES (2, 'Antioquia', 'ANT', 1);
INSERT INTO estado VALUES (3, 'Jalisco', 'JAL', 2);

INSERT INTO ciudad VALUES (1, 'Bogotá', 8000000, 1);
INSERT INTO ciudad VALUES (2, 'Medellín', 2500000, 2);
INSERT INTO ciudad VALUES (3, 'Guadalajara', 1500000, 3);
INSERT INTO ciudad VALUES (4, 'Zapopan', 1400000, 3);

-- Consulta: Jerarquía completa
SELECT 
    p.nombre AS pais,
    e.nombre AS estado,
    c.nombre AS ciudad,
    TO_CHAR(c.poblacion, '999,999,999') AS poblacion
FROM pais p
JOIN estado e ON p.pais_id = e.pais_id
JOIN ciudad c ON e.estado_id = c.estado_id
ORDER BY p.nombre, e.nombre, c.nombre;

-- ============================================================================
-- SECCIÓN 3: RELACIONES MUCHOS A MUCHOS (N:M)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- EJEMPLO 3.1: RELACIÓN N:M BÁSICA CON ATRIBUTOS (<—<)
-- ----------------------------------------------------------------------------
-- Caso de uso: Estudiantes se inscriben en cursos. La inscripción tiene
-- información adicional (fecha, calificación, estado).

CREATE TABLE estudiante (
    estudiante_id NUMBER PRIMARY KEY,
    codigo_estudiante VARCHAR2(20) NOT NULL UNIQUE,
    nombre VARCHAR2(100) NOT NULL,
    apellido VARCHAR2(100) NOT NULL,
    email VARCHAR2(100) UNIQUE,
    fecha_ingreso DATE NOT NULL,
    carrera VARCHAR2(100)
);

CREATE TABLE curso (
    curso_id NUMBER PRIMARY KEY,
    codigo_curso VARCHAR2(10) NOT NULL UNIQUE,
    nombre VARCHAR2(100) NOT NULL,
    creditos NUMBER NOT NULL CHECK (creditos BETWEEN 1 AND 6),
    departamento VARCHAR2(50),
    cupo_maximo NUMBER DEFAULT 30
);

-- Tabla intermedia con atributos adicionales
CREATE TABLE inscripcion (
    estudiante_id NUMBER,
    curso_id NUMBER,
    periodo VARCHAR2(10) NOT NULL, -- Ej: "2024-1", "2024-2"
    fecha_inscripcion DATE DEFAULT SYSDATE,
    calificacion NUMBER(3,1) CHECK (calificacion BETWEEN 0 AND 5),
    estado VARCHAR2(20) DEFAULT 'Activo' 
        CHECK (estado IN ('Activo', 'Retirado', 'Completado', 'Reprobado')),
    asistencia_porcentaje NUMBER(5,2),
    PRIMARY KEY (estudiante_id, curso_id, periodo),
    CONSTRAINT fk_insc_estudiante 
        FOREIGN KEY (estudiante_id) 
        REFERENCES estudiante(estudiante_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_insc_curso 
        FOREIGN KEY (curso_id) 
        REFERENCES curso(curso_id)
        ON DELETE CASCADE
);

-- Datos de ejemplo
INSERT INTO estudiante VALUES (1, 'EST001', 'Pedro', 'Ramírez', 'pedro@universidad.edu', DATE '2022-01-15', 'Ingeniería de Sistemas');
INSERT INTO estudiante VALUES (2, 'EST002', 'Laura', 'Fernández', 'laura@universidad.edu', DATE '2022-01-15', 'Ingeniería de Sistemas');
INSERT INTO estudiante VALUES (3, 'EST003', 'Carlos', 'Mendoza', 'carlos@universidad.edu', DATE '2023-01-20', 'Matemáticas');

INSERT INTO curso VALUES (1, 'BD101', 'Bases de Datos', 4, 'Sistemas', 30);
INSERT INTO curso VALUES (2, 'PROG201', 'Programación Avanzada', 5, 'Sistemas', 25);
INSERT INTO curso VALUES (3, 'MAT301', 'Cálculo Diferencial', 4, 'Matemáticas', 35);
INSERT INTO curso VALUES (4, 'EST201', 'Estadística', 3, 'Matemáticas', 30);

-- Pedro inscrito en 3 cursos
INSERT INTO inscripcion VALUES (1, 1, '2024-1', DATE '2024-01-10', 4.5, 'Completado', 95.5);
INSERT INTO inscripcion VALUES (1, 2, '2024-1', DATE '2024-01-10', 4.2, 'Completado', 92.0);
INSERT INTO inscripcion VALUES (1, 4, '2024-2', DATE '2024-06-15', NULL, 'Activo', NULL);

-- Laura inscrita en 2 cursos
INSERT INTO inscripcion VALUES (2, 1, '2024-1', DATE '2024-01-12', 4.8, 'Completado', 98.0);
INSERT INTO inscripcion VALUES (2, 3, '2024-2', DATE '2024-06-15', NULL, 'Activo', NULL);

-- Carlos inscrito en 2 cursos
INSERT INTO inscripcion VALUES (3, 3, '2024-1', DATE '2024-01-15', 3.5, 'Completado', 85.0);
INSERT INTO inscripcion VALUES (3, 4, '2024-2', DATE '2024-06-15', NULL, 'Activo', NULL);

-- Consulta: Historial académico de estudiante
SELECT 
    e.codigo_estudiante,
    e.nombre || ' ' || e.apellido AS estudiante,
    c.codigo_curso,
    c.nombre AS curso,
    i.periodo,
    COALESCE(TO_CHAR(i.calificacion, '9.9'), 'En curso') AS nota,
    i.estado
FROM estudiante e
JOIN inscripcion i ON e.estudiante_id = i.estudiante_id
JOIN curso c ON i.curso_id = c.curso_id
WHERE e.estudiante_id = 1
ORDER BY i.periodo DESC, c.codigo_curso;

-- Consulta: Cursos con estudiantes inscritos
SELECT 
    c.codigo_curso,
    c.nombre AS curso,
    c.cupo_maximo,
    COUNT(DISTINCT i.estudiante_id) AS estudiantes_inscritos,
    c.cupo_maximo - COUNT(DISTINCT i.estudiante_id) AS cupos_disponibles,
    ROUND(AVG(i.calificacion), 2) AS promedio_curso
FROM curso c
LEFT JOIN inscripcion i ON c.curso_id = i.curso_id AND i.periodo = '2024-2'
GROUP BY c.curso_id, c.codigo_curso, c.nombre, c.cupo_maximo
ORDER BY c.codigo_curso;

-- ----------------------------------------------------------------------------
-- EJEMPLO 3.2: RELACIÓN N:M CON ROLES Y FECHAS
-- ----------------------------------------------------------------------------
-- Caso de uso: Empleados trabajan en proyectos con roles específicos
-- y períodos de tiempo definidos.

CREATE TABLE proyecto (
    proyecto_id NUMBER PRIMARY KEY,
    codigo_proyecto VARCHAR2(20) NOT NULL UNIQUE,
    nombre VARCHAR2(150) NOT NULL,
    descripcion CLOB,
    fecha_inicio DATE NOT NULL,
    fecha_fin_estimada DATE,
    fecha_fin_real DATE,
    presupuesto NUMBER(12,2),
    estado VARCHAR2(20) DEFAULT 'Planificación'
        CHECK (estado IN ('Planificación', 'En Progreso', 'En Pausa', 'Completado', 'Cancelado'))
);

CREATE TABLE empleado_proyecto (
    empleado_id NUMBER PRIMARY KEY,
    codigo_empleado VARCHAR2(20) NOT NULL UNIQUE,
    nombre_completo VARCHAR2(150) NOT NULL,
    email VARCHAR2(100),
    especialidad VARCHAR2(50)
);

CREATE TABLE rol_proyecto (
    rol_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(50) NOT NULL UNIQUE,
    descripcion VARCHAR2(200),
    tarifa_hora NUMBER(8,2) -- Tarifa por hora para el rol
);

-- Tabla intermedia N:M con rol y fechas
CREATE TABLE asignacion_proyecto (
    asignacion_id NUMBER PRIMARY KEY,
    proyecto_id NUMBER NOT NULL,
    empleado_id NUMBER NOT NULL,
    rol_id NUMBER NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE,
    horas_asignadas NUMBER,
    horas_trabajadas NUMBER DEFAULT 0,
    porcentaje_dedicacion NUMBER(5,2) DEFAULT 100 CHECK (porcentaje_dedicacion BETWEEN 0 AND 100),
    CONSTRAINT fk_asig_proyecto 
        FOREIGN KEY (proyecto_id) 
        REFERENCES proyecto(proyecto_id),
    CONSTRAINT fk_asig_empleado 
        FOREIGN KEY (empleado_id) 
        REFERENCES empleado_proyecto(empleado_id),
    CONSTRAINT fk_asig_rol 
        FOREIGN KEY (rol_id) 
        REFERENCES rol_proyecto(rol_id),
    CONSTRAINT uk_asig_unica 
        UNIQUE (proyecto_id, empleado_id, rol_id, fecha_inicio)
);

-- Crear secuencia para asignacion_id
CREATE SEQUENCE seq_asignacion START WITH 1 INCREMENT BY 1;

-- Datos de ejemplo
INSERT INTO proyecto VALUES (1, 'PRY001', 'Sistema de Facturación', 
    'Desarrollo de sistema web para facturación electrónica', 
    DATE '2024-01-01', DATE '2024-06-30', NULL, 150000, 'En Progreso');
    
INSERT INTO proyecto VALUES (2, 'PRY002', 'App Móvil Clientes', 
    'Aplicación móvil para atención al cliente', 
    DATE '2024-03-01', DATE '2024-08-31', NULL, 100000, 'En Progreso');

INSERT INTO empleado_proyecto VALUES (1, 'EMP001', 'Ana García', 'ana.garcia@empresa.com', 'Backend');
INSERT INTO empleado_proyecto VALUES (2, 'EMP002', 'Luis Morales', 'luis.morales@empresa.com', 'Frontend');
INSERT INTO empleado_proyecto VALUES (3, 'EMP003', 'Carmen Silva', 'carmen.silva@empresa.com', 'QA');
INSERT INTO empleado_proyecto VALUES (4, 'EMP004', 'Roberto Paz', 'roberto.paz@empresa.com', 'DevOps');

INSERT INTO rol_proyecto VALUES (1, 'Líder Técnico', 'Responsable técnico del proyecto', 85.00);
INSERT INTO rol_proyecto VALUES (2, 'Desarrollador Senior', 'Desarrollo de funcionalidades complejas', 65.00);
INSERT INTO rol_proyecto VALUES (3, 'Desarrollador Junior', 'Desarrollo de funcionalidades básicas', 40.00);
INSERT INTO rol_proyecto VALUES (4, 'Tester QA', 'Pruebas y aseguramiento de calidad', 50.00);

-- Ana es líder en PRY001 y desarrolladora en PRY002
INSERT INTO asignacion_proyecto VALUES (seq_asignacion.NEXTVAL, 1, 1, 1, DATE '2024-01-01', NULL, 320, 280, 80);
INSERT INTO asignacion_proyecto VALUES (seq_asignacion.NEXTVAL, 2, 1, 2, DATE '2024-03-01', NULL, 160, 120, 40);

-- Luis trabaja en ambos proyectos
INSERT INTO asignacion_proyecto VALUES (seq_asignacion.NEXTVAL, 1, 2, 2, DATE '2024-01-15', NULL, 400, 350, 100);
INSERT INTO asignacion_proyecto VALUES (seq_asignacion.NEXTVAL, 2, 2, 2, DATE '2024-03-01', DATE '2024-05-31', 200, 200, 50);

-- Carmen en QA de ambos
INSERT INTO asignacion_proyecto VALUES (seq_asignacion.NEXTVAL, 1, 3, 4, DATE '2024-02-01', NULL, 240, 180, 60);
INSERT INTO asignacion_proyecto VALUES (seq_asignacion.NEXTVAL, 2, 3, 4, DATE '2024-04-01', NULL, 160, 100, 40);

-- Consulta: Vista completa de asignaciones
SELECT 
    p.codigo_proyecto,
    p.nombre AS proyecto,
    e.nombre_completo AS empleado,
    r.nombre AS rol,
    a.fecha_inicio,
    a.fecha_fin,
    a.horas_asignadas,
    a.horas_trabajadas,
    ROUND((a.horas_trabajadas / a.horas_asignadas * 100), 1) AS porcentaje_avance,
    a.horas_trabajadas * r.tarifa_hora AS costo_real
FROM asignacion_proyecto a
JOIN proyecto p ON a.proyecto_id = p.proyecto_id
JOIN empleado_proyecto e ON a.empleado_id = e.empleado_id
JOIN rol_proyecto r ON a.rol_id = r.rol_id
ORDER BY p.codigo_proyecto, e.nombre_completo;

-- Consulta: Recursos por proyecto
SELECT 
    p.codigo_proyecto,
    p.nombre AS proyecto,
    COUNT(DISTINCT a.empleado_id) AS total_empleados,
    SUM(a.horas_asignadas) AS horas_totales_asignadas,
    SUM(a.horas_trabajadas) AS horas_totales_trabajadas,
    TO_CHAR(SUM(a.horas_trabajadas * r.tarifa_hora), '$999,999.99') AS costo_total_real,
    TO_CHAR(p.presupuesto, '$999,999.99') AS presupuesto
FROM proyecto p
LEFT JOIN asignacion_proyecto a ON p.proyecto_id = a.proyecto_id
LEFT JOIN rol_proyecto r ON a.rol_id = r.rol_id
GROUP BY p.proyecto_id, p.codigo_proyecto, p.nombre, p.presupuesto
ORDER BY p.codigo_proyecto;

-- ============================================================================
-- SECCIÓN 4: RELACIONES RECURSIVAS (SELF-REFERENCING)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- EJEMPLO 4.1: JERARQUÍA ORGANIZACIONAL SIMPLE
-- ----------------------------------------------------------------------------
-- Caso de uso: Estructura de reportes en una empresa (jefe-subordinado)

CREATE TABLE empleado_jerarquia (
    empleado_id NUMBER PRIMARY KEY,
    codigo VARCHAR2(20) NOT NULL UNIQUE,
    nombre VARCHAR2(100) NOT NULL,
    puesto VARCHAR2(100) NOT NULL,
    nivel_jerarquico NUMBER,
    jefe_id NUMBER, -- Referencia recursiva
    fecha_inicio_puesto DATE,
    CONSTRAINT fk_emp_jefe 
        FOREIGN KEY (jefe_id) 
        REFERENCES empleado_jerarquia(empleado_id)
);

-- Datos de ejemplo - jerarquía de 4 niveles
-- Nivel 1: CEO
INSERT INTO empleado_jerarquia VALUES (1, 'CEO001', 'María Directora', 'CEO', 1, NULL, DATE '2015-01-01');

-- Nivel 2: VPs
INSERT INTO empleado_jerarquia VALUES (2, 'VP001', 'Carlos VP Operaciones', 'VP Operaciones', 2, 1, DATE '2016-03-15');
INSERT INTO empleado_jerarquia VALUES (3, 'VP002', 'Ana VP Tecnología', 'VP Tecnología', 2, 1, DATE '2016-03-15');
INSERT INTO empleado_jerarquia VALUES (4, 'VP003', 'Luis VP Ventas', 'VP Ventas', 2, 1, DATE '2017-01-10');

-- Nivel 3: Gerentes
INSERT INTO empleado_jerarquia VALUES (5, 'GER001', 'Pedro Gerente IT', 'Gerente IT', 3, 3, DATE '2018-06-01');
INSERT INTO empleado_jerarquia VALUES (6, 'GER002', 'Sofia Gerente Desarrollo', 'Gerente Desarrollo', 3, 3, DATE '2018-06-01');
INSERT INTO empleado_jerarquia VALUES (7, 'GER003', 'Roberto Gerente Regional', 'Gerente Regional', 3, 4, DATE '2019-02-15');

-- Nivel 4: Empleados
INSERT INTO empleado_jerarquia VALUES (8, 'DEV001', 'Laura Desarrolladora', 'Desarrolladora Senior', 4, 6, DATE '2020-01-15');
INSERT INTO empleado_jerarquia VALUES (9, 'DEV002', 'Diego Desarrollador', 'Desarrollador', 4, 6, DATE '2021-03-20');
INSERT INTO empleado_jerarquia VALUES (10, 'VEN001', 'Carmen Vendedora', 'Ejecutiva de Ventas', 4, 7, DATE '2020-08-10');

-- Consulta: Ver jerarquía con jefe directo
SELECT 
    e.codigo,
    e.nombre AS empleado,
    e.puesto,
    e.nivel_jerarquico,
    j.nombre AS jefe_directo,
    j.puesto AS puesto_jefe
FROM empleado_jerarquia e
LEFT JOIN empleado_jerarquia j ON e.jefe_id = j.empleado_id
ORDER BY e.nivel_jerarquico, e.codigo;

-- Consulta: Contar subordinados directos
SELECT 
    j.codigo,
    j.nombre AS jefe,
    j.puesto,
    COUNT(e.empleado_id) AS subordinados_directos
FROM empleado_jerarquia j
LEFT JOIN empleado_jerarquia e ON j.empleado_id = e.jefe_id
GROUP BY j.empleado_id, j.codigo, j.nombre, j.puesto
ORDER BY subordinados_directos DESC;

-- Consulta recursiva: Ver toda la cadena de mando hacia arriba
WITH jerarquia_recursiva AS (
    -- Caso base: empleado específico
    SELECT 
        empleado_id,
        codigo,
        nombre,
        puesto,
        jefe_id,
        1 AS nivel
    FROM empleado_jerarquia
    WHERE empleado_id = 8 -- Laura Desarrolladora
    
    UNION ALL
    
    -- Caso recursivo: obtener jefes
    SELECT 
        e.empleado_id,
        e.codigo,
        e.nombre,
        e.puesto,
        e.jefe_id,
        jr.nivel + 1
    FROM empleado_jerarquia e
    JOIN jerarquia_recursiva jr ON e.empleado_id = jr.jefe_id
)
SELECT 
    nivel,
    codigo,
    nombre,
    puesto
FROM jerarquia_recursiva
ORDER BY nivel;

-- ----------------------------------------------------------------------------
-- EJEMPLO 4.2: ESTRUCTURA DE CATEGORÍAS (ÁRBOL)
-- ----------------------------------------------------------------------------
-- Caso de uso: Categorías de productos con subcategorías (anidadas)

CREATE TABLE categoria_producto (
    categoria_id NUMBER PRIMARY KEY,
    codigo VARCHAR2(20) NOT NULL UNIQUE,
    nombre VARCHAR2(100) NOT NULL,
    descripcion VARCHAR2(500),
    categoria_padre_id NUMBER, -- Referencia recursiva
    nivel NUMBER NOT NULL,
    orden_display NUMBER,
    activo CHAR(1) DEFAULT 'S' CHECK (activo IN ('S', 'N')),
    CONSTRAINT fk_cat_padre 
        FOREIGN KEY (categoria_padre_id) 
        REFERENCES categoria_producto(categoria_id)
);

-- Datos de ejemplo - estructura de e-commerce
-- Nivel 1 (Categorías principales)
INSERT INTO categoria_producto VALUES (1, 'ELEC', 'Electrónica', 'Productos electrónicos', NULL, 1, 1, 'S');
INSERT INTO categoria_producto VALUES (2, 'ROPA', 'Ropa y Accesorios', 'Vestimenta y complementos', NULL, 1, 2, 'S');
INSERT INTO categoria_producto VALUES (3, 'HOGAR', 'Hogar y Cocina', 'Artículos para el hogar', NULL, 1, 3, 'S');

-- Nivel 2 (Subcategorías)
INSERT INTO categoria_producto VALUES (10, 'ELEC-COMP', 'Computadores', 'Laptops y desktops', 1, 2, 1, 'S');
INSERT INTO categoria_producto VALUES (11, 'ELEC-CEL', 'Celulares', 'Smartphones y accesorios', 1, 2, 2, 'S');
INSERT INTO categoria_producto VALUES (12, 'ELEC-AUD', 'Audio', 'Audífonos y parlantes', 1, 2, 3, 'S');

INSERT INTO categoria_producto