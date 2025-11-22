-- ============================================================================
-- GUÍA COMPLETA: RELACIONES EN ERD (NOTACIÓN ORACLE) CON SQL
-- ============================================================================
-- La notación Oracle (también llamada "Pata de Gallo" o Crow's Foot) usa:
-- Símbolos en el extremo de las líneas para indicar cardinalidad:
-- | = Uno (obligatorio)
-- O = Cero (opcional)
-- < = Muchos
--
-- Combinaciones comunes:
-- |—| = Uno a Uno (obligatorio en ambos lados)
-- |—O = Uno a Cero o Uno (opcional en un lado)
-- |—< = Uno a Muchos
-- O—< = Cero o Uno a Muchos
-- <—< = Muchos a Muchos
-- ============================================================================

-- ============================================================================
-- 1. RELACIÓN UNO A UNO (1:1) - OBLIGATORIA EN AMBOS LADOS
-- ============================================================================
-- Notación: |—|
-- Ejemplo: Una persona tiene exactamente un pasaporte, y un pasaporte 
-- pertenece a exactamente una persona.

CREATE TABLE persona (
    persona_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    fecha_nacimiento DATE
);

CREATE TABLE pasaporte (
    pasaporte_id NUMBER PRIMARY KEY,
    numero_pasaporte VARCHAR2(20) NOT NULL UNIQUE,
    fecha_emision DATE NOT NULL,
    fecha_expiracion DATE NOT NULL,
    persona_id NUMBER NOT NULL UNIQUE, -- UNIQUE hace la relación 1:1
    CONSTRAINT fk_pasaporte_persona 
        FOREIGN KEY (persona_id) 
        REFERENCES persona(persona_id)
);

-- Inserción de ejemplo
INSERT INTO persona VALUES (1, 'Juan Pérez', DATE '1990-05-15');
INSERT INTO pasaporte VALUES (100, 'AB123456', DATE '2020-01-01', DATE '2030-01-01', 1);

-- ============================================================================
-- 2. RELACIÓN UNO A CERO O UNO (1:0..1) - OPCIONAL EN UN LADO
-- ============================================================================
-- Notación: |—O
-- Ejemplo: Un empleado puede tener o no un vehículo asignado de la empresa,
-- pero un vehículo siempre debe estar asignado a un empleado.

CREATE TABLE empleado (
    empleado_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    departamento VARCHAR2(50)
);

CREATE TABLE vehiculo_empresa (
    vehiculo_id NUMBER PRIMARY KEY,
    placa VARCHAR2(10) NOT NULL UNIQUE,
    modelo VARCHAR2(50),
    empleado_id NUMBER UNIQUE, -- UNIQUE para 1:1, pero permite NULL
    CONSTRAINT fk_vehiculo_empleado 
        FOREIGN KEY (empleado_id) 
        REFERENCES empleado(empleado_id)
);

-- Inserción de ejemplo
INSERT INTO empleado VALUES (1, 'María García', 'Ventas');
INSERT INTO empleado VALUES (2, 'Carlos López', 'IT');
INSERT INTO vehiculo_empresa VALUES (200, 'ABC-123', 'Toyota Corolla', 1);
INSERT INTO vehiculo_empresa VALUES (201, 'XYZ-789', 'Honda Civic', NULL); -- Sin asignar

-- ============================================================================
-- 3. RELACIÓN UNO A MUCHOS (1:N) - OBLIGATORIA
-- ============================================================================
-- Notación: |—<
-- Ejemplo: Un departamento tiene muchos empleados, y cada empleado 
-- pertenece a exactamente un departamento.

CREATE TABLE departamento (
    departamento_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    ubicacion VARCHAR2(100)
);

CREATE TABLE empleado_dept (
    empleado_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    salario NUMBER(10,2),
    departamento_id NUMBER NOT NULL, -- NOT NULL = obligatorio
    CONSTRAINT fk_empleado_dept 
        FOREIGN KEY (departamento_id) 
        REFERENCES departamento(departamento_id)
);

-- Inserción de ejemplo
INSERT INTO departamento VALUES (10, 'Recursos Humanos', 'Piso 3');
INSERT INTO departamento VALUES (20, 'Tecnología', 'Piso 5');
INSERT INTO empleado_dept VALUES (1, 'Ana Martínez', 50000, 10);
INSERT INTO empleado_dept VALUES (2, 'Luis Rodríguez', 60000, 10);
INSERT INTO empleado_dept VALUES (3, 'Sofia Chen', 75000, 20);

-- ============================================================================
-- 4. RELACIÓN CERO O UNO A MUCHOS (0..1:N) - OPCIONAL
-- ============================================================================
-- Notación: O—<
-- Ejemplo: Un cliente puede tener muchas órdenes, pero una orden debe 
-- pertenecer a un cliente. Un cliente puede existir sin órdenes.

CREATE TABLE cliente (
    cliente_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    email VARCHAR2(100)
);

CREATE TABLE orden (
    orden_id NUMBER PRIMARY KEY,
    fecha_orden DATE NOT NULL,
    total NUMBER(10,2),
    cliente_id NUMBER, -- Permite NULL = opcional
    CONSTRAINT fk_orden_cliente 
        FOREIGN KEY (cliente_id) 
        REFERENCES cliente(cliente_id)
);

-- Inserción de ejemplo
INSERT INTO cliente VALUES (1, 'Empresa ABC', 'contacto@abc.com');
INSERT INTO cliente VALUES (2, 'Empresa XYZ', 'info@xyz.com');
INSERT INTO orden VALUES (1001, DATE '2024-01-15', 1500.00, 1);
INSERT INTO orden VALUES (1002, DATE '2024-02-20', 2300.00, 1);
INSERT INTO orden VALUES (1003, DATE '2024-03-10', 800.00, NULL); -- Órden sin cliente

-- ============================================================================
-- 5. RELACIÓN MUCHOS A MUCHOS (N:M)
-- ============================================================================
-- Notación: <—<
-- Ejemplo: Un estudiante puede inscribirse en muchos cursos, y un curso 
-- puede tener muchos estudiantes. Requiere tabla intermedia.

CREATE TABLE estudiante (
    estudiante_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    carrera VARCHAR2(100)
);

CREATE TABLE curso (
    curso_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    creditos NUMBER
);

-- Tabla intermedia (junction table)
CREATE TABLE inscripcion (
    estudiante_id NUMBER,
    curso_id NUMBER,
    fecha_inscripcion DATE NOT NULL,
    calificacion NUMBER(3,1),
    PRIMARY KEY (estudiante_id, curso_id), -- Clave primaria compuesta
    CONSTRAINT fk_inscripcion_estudiante 
        FOREIGN KEY (estudiante_id) 
        REFERENCES estudiante(estudiante_id),
    CONSTRAINT fk_inscripcion_curso 
        FOREIGN KEY (curso_id) 
        REFERENCES curso(curso_id)
);

-- Inserción de ejemplo
INSERT INTO estudiante VALUES (1, 'Pedro Sánchez', 'Ingeniería');
INSERT INTO estudiante VALUES (2, 'Laura Torres', 'Medicina');
INSERT INTO curso VALUES (101, 'Bases de Datos', 4);
INSERT INTO curso VALUES (102, 'Programación', 5);
INSERT INTO curso VALUES (103, 'Matemáticas', 4);

-- Pedro inscrito en 2 cursos
INSERT INTO inscripcion VALUES (1, 101, DATE '2024-01-10', 4.5);
INSERT INTO inscripcion VALUES (1, 102, DATE '2024-01-10', 4.0);
-- Laura inscrita en 2 cursos
INSERT INTO inscripcion VALUES (2, 102, DATE '2024-01-12', 4.8);
INSERT INTO inscripcion VALUES (2, 103, DATE '2024-01-12', 4.2);

-- ============================================================================
-- 6. RELACIÓN RECURSIVA (SELF-REFERENCING) - JERÁRQUICA
-- ============================================================================
-- Ejemplo: Empleados que reportan a otros empleados (estructura de jefes)

CREATE TABLE empleado_jerarquia (
    empleado_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    puesto VARCHAR2(50),
    jefe_id NUMBER, -- Referencia a otro empleado (puede ser NULL)
    CONSTRAINT fk_empleado_jefe 
        FOREIGN KEY (jefe_id) 
        REFERENCES empleado_jerarquia(empleado_id)
);

-- Inserción de ejemplo
INSERT INTO empleado_jerarquia VALUES (1, 'CEO Director', 'Director General', NULL);
INSERT INTO empleado_jerarquia VALUES (2, 'Gerente RH', 'Gerente', 1);
INSERT INTO empleado_jerarquia VALUES (3, 'Gerente IT', 'Gerente', 1);
INSERT INTO empleado_jerarquia VALUES (4, 'Analista RH', 'Analista', 2);
INSERT INTO empleado_jerarquia VALUES (5, 'Desarrollador', 'Programador', 3);

-- ============================================================================
-- 7. RELACIÓN IDENTIFICADORA (IDENTIFYING RELATIONSHIP)
-- ============================================================================
-- La clave primaria de la entidad hija incluye la clave foránea del padre
-- Ejemplo: Una orden tiene líneas de detalle, donde el número de línea 
-- solo tiene sentido dentro de una orden específica.

CREATE TABLE orden_identificadora (
    orden_id NUMBER PRIMARY KEY,
    fecha DATE NOT NULL,
    cliente VARCHAR2(100)
);

CREATE TABLE linea_detalle (
    orden_id NUMBER,
    linea_numero NUMBER, -- Parte de la PK
    producto VARCHAR2(100) NOT NULL,
    cantidad NUMBER NOT NULL,
    precio NUMBER(10,2) NOT NULL,
    PRIMARY KEY (orden_id, linea_numero), -- PK compuesta
    CONSTRAINT fk_linea_orden 
        FOREIGN KEY (orden_id) 
        REFERENCES orden_identificadora(orden_id)
        ON DELETE CASCADE -- Borra líneas si se borra la orden
);

-- Inserción de ejemplo
INSERT INTO orden_identificadora VALUES (5001, DATE '2024-11-01', 'Cliente A');
INSERT INTO linea_detalle VALUES (5001, 1, 'Laptop', 2, 1200.00);
INSERT INTO linea_detalle VALUES (5001, 2, 'Mouse', 5, 25.00);
INSERT INTO linea_detalle VALUES (5001, 3, 'Teclado', 3, 75.00);

-- ============================================================================
-- 8. RELACIÓN TERNARIA (3 ENTIDADES)
-- ============================================================================
-- Ejemplo: Un proyecto es realizado por un empleado usando una herramienta

CREATE TABLE proyecto (
    proyecto_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    fecha_inicio DATE
);

CREATE TABLE herramienta (
    herramienta_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(50) NOT NULL,
    tipo VARCHAR2(50)
);

CREATE TABLE empleado_proyecto (
    empleado_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL
);

-- Tabla ternaria
CREATE TABLE asignacion_proyecto (
    proyecto_id NUMBER,
    empleado_id NUMBER,
    herramienta_id NUMBER,
    horas_asignadas NUMBER,
    fecha_asignacion DATE,
    PRIMARY KEY (proyecto_id, empleado_id, herramienta_id),
    CONSTRAINT fk_asig_proyecto 
        FOREIGN KEY (proyecto_id) 
        REFERENCES proyecto(proyecto_id),
    CONSTRAINT fk_asig_empleado 
        FOREIGN KEY (empleado_id) 
        REFERENCES empleado_proyecto(empleado_id),
    CONSTRAINT fk_asig_herramienta 
        FOREIGN KEY (herramienta_id) 
        REFERENCES herramienta(herramienta_id)
);

-- Inserción de ejemplo
INSERT INTO proyecto VALUES (1, 'Sistema Web', DATE '2024-01-01');
INSERT INTO herramienta VALUES (1, 'Oracle Database', 'Base de Datos');
INSERT INTO empleado_proyecto VALUES (1, 'Roberto Díaz');
INSERT INTO asignacion_proyecto VALUES (1, 1, 1, 40, DATE '2024-01-15');

-- ============================================================================
-- 9. CONSULTAS ÚTILES PARA VERIFICAR RELACIONES
-- ============================================================================

-- Ver estructura de relaciones 1:N
SELECT 
    e.nombre AS empleado,
    d.nombre AS departamento
FROM empleado_dept e
JOIN departamento d ON e.departamento_id = d.departamento_id
ORDER BY d.nombre, e.nombre;

-- Ver relaciones N:M con datos agregados
SELECT 
    e.nombre AS estudiante,
    COUNT(i.curso_id) AS total_cursos,
    AVG(i.calificacion) AS promedio
FROM estudiante e
LEFT JOIN inscripcion i ON e.estudiante_id = i.estudiante_id
GROUP BY e.estudiante_id, e.nombre;

-- Ver jerarquía recursiva
SELECT 
    e.nombre AS empleado,
    e.puesto,
    j.nombre AS jefe
FROM empleado_jerarquia e
LEFT JOIN empleado_jerarquia j ON e.jefe_id = j.empleado_id
ORDER BY e.empleado_id;

-- Ver relación identificadora con detalle
SELECT 
    o.orden_id,
    o.fecha,
    ld.linea_numero,
    ld.producto,
    ld.cantidad * ld.precio AS subtotal
FROM orden_identificadora o
JOIN linea_detalle ld ON o.orden_id = ld.orden_id
ORDER BY o.orden_id, ld.linea_numero;

-- ============================================================================
-- RESUMEN DE IMPLEMENTACIÓN SQL SEGÚN CARDINALIDAD
-- ============================================================================
/*
1:1 Obligatorio (|—|)
   → FK + UNIQUE + NOT NULL en tabla hija

1:0..1 Opcional (|—O)
   → FK + UNIQUE (sin NOT NULL) en tabla hija

1:N Obligatorio (|—<)
   → FK + NOT NULL en tabla hija (lado N)

0..1:N Opcional (O—<)
   → FK (permite NULL) en tabla hija

N:M (<—<)
   → Tabla intermedia con FK a ambas tablas
   → PK compuesta de ambas FK

Recursiva
   → FK que apunta a la misma tabla

Identificadora
   → FK es parte de la PK en tabla dependiente

Ternaria
   → Tabla intermedia con 3 FK
   → PK compuesta de las 3 FK
*/