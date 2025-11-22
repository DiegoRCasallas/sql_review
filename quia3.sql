-- ============================================================================
-- GUÍA MAESTRA AVANZADA: RELACIONES ERD ORACLE CON CASOS EMPRESARIALES COMPLEJOS
-- ============================================================================
-- Esta guía cubre escenarios del mundo real con múltiples relaciones entrelazadas,
-- restricciones de integridad avanzadas, triggers, y consultas analíticas complejas.
-- ============================================================================

-- ============================================================================
-- CASO DE ESTUDIO 1: SISTEMA HOSPITALARIO COMPLETO
-- ============================================================================
-- Demuestra: Relaciones múltiples, jerarquías, históricos, y restricciones complejas

-- TABLA: Especialidades médicas (con estructura jerárquica)
CREATE TABLE especialidad_medica (
    especialidad_id NUMBER PRIMARY KEY,
    codigo VARCHAR2(10) NOT NULL UNIQUE,
    nombre VARCHAR2(100) NOT NULL,
    especialidad_padre_id NUMBER, -- Subespecialidades
    requiere_certificacion CHAR(1) DEFAULT 'S',
    anos_formacion NUMBER,
    CONSTRAINT fk_esp_padre FOREIGN KEY (especialidad_padre_id) 
        REFERENCES especialidad_medica(especialidad_id)
);

-- TABLA: Doctores con múltiples especialidades y estado laboral
CREATE TABLE doctor (
    doctor_id NUMBER PRIMARY KEY,
    numero_licencia VARCHAR2(20) NOT NULL UNIQUE,
    nombres VARCHAR2(100) NOT NULL,
    apellidos VARCHAR2(100) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    fecha_contratacion DATE NOT NULL,
    estado VARCHAR2(20) DEFAULT 'Activo' 
        CHECK (estado IN ('Activo', 'Licencia', 'Suspendido', 'Retirado')),
    CONSTRAINT chk_edad_doctor CHECK (
        MONTHS_BETWEEN(fecha_contratacion, fecha_nacimiento) / 12 >= 25
    )
);

-- RELACIÓN N:M: Doctor-Especialidad con fechas de certificación
CREATE TABLE doctor_especialidad (
    doctor_id NUMBER,
    especialidad_id NUMBER,
    fecha_certificacion DATE NOT NULL,
    fecha_renovacion DATE,
    numero_certificado VARCHAR2(50) NOT NULL,
    institucion_certificadora VARCHAR2(200),
    es_principal CHAR(1) DEFAULT 'N' CHECK (es_principal IN ('S', 'N')),
    PRIMARY KEY (doctor_id, especialidad_id),
    CONSTRAINT fk_de_doctor FOREIGN KEY (doctor_id) 
        REFERENCES doctor(doctor_id) ON DELETE CASCADE,
    CONSTRAINT fk_de_especialidad FOREIGN KEY (especialidad_id) 
        REFERENCES especialidad_medica(especialidad_id)
);

-- TABLA: Pacientes con historial
CREATE TABLE paciente (
    paciente_id NUMBER PRIMARY KEY,
    numero_historia VARCHAR2(20) NOT NULL UNIQUE,
    nombres VARCHAR2(100) NOT NULL,
    apellidos VARCHAR2(100) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    tipo_sangre VARCHAR2(5) CHECK (tipo_sangre IN ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-')),
    genero CHAR(1) CHECK (genero IN ('M', 'F', 'O')),
    telefono VARCHAR2(20),
    email VARCHAR2(100),
    direccion VARCHAR2(300),
    contacto_emergencia_nombre VARCHAR2(200),
    contacto_emergencia_telefono VARCHAR2(20),
    fecha_primer_visita DATE DEFAULT SYSDATE,
    estado VARCHAR2(20) DEFAULT 'Activo' 
        CHECK (estado IN ('Activo', 'Inactivo', 'Fallecido'))
);

-- TABLA: Consultorios/Salas del hospital
CREATE TABLE consultorio (
    consultorio_id NUMBER PRIMARY KEY,
    numero VARCHAR2(10) NOT NULL UNIQUE,
    piso NUMBER NOT NULL,
    edificio VARCHAR2(50),
    tipo VARCHAR2(30) CHECK (tipo IN ('Consultorio', 'Quirófano', 'Emergencia', 'UCI')),
    capacidad NUMBER DEFAULT 1,
    equipamiento CLOB,
    estado VARCHAR2(20) DEFAULT 'Disponible' 
        CHECK (estado IN ('Disponible', 'Ocupado', 'Mantenimiento', 'Cerrado'))
);

-- TABLA: Citas médicas (relación compleja entre Doctor, Paciente, Consultorio)
CREATE TABLE cita_medica (
    cita_id NUMBER PRIMARY KEY,
    paciente_id NUMBER NOT NULL,
    doctor_id NUMBER NOT NULL,
    consultorio_id NUMBER,
    fecha_hora_programada TIMESTAMP NOT NULL,
    fecha_hora_inicio TIMESTAMP,
    fecha_hora_fin TIMESTAMP,
    motivo_consulta VARCHAR2(500) NOT NULL,
    tipo_cita VARCHAR2(30) DEFAULT 'Programada' 
        CHECK (tipo_cita IN ('Programada', 'Urgencia', 'Control', 'Especializada')),
    estado VARCHAR2(30) DEFAULT 'Programada' 
        CHECK (estado IN ('Programada', 'Confirmada', 'En Curso', 'Completada', 'Cancelada', 'No Asistió')),
    observaciones CLOB,
    costo NUMBER(10,2),
    CONSTRAINT fk_cita_paciente FOREIGN KEY (paciente_id) 
        REFERENCES paciente(paciente_id),
    CONSTRAINT fk_cita_doctor FOREIGN KEY (doctor_id) 
        REFERENCES doctor(doctor_id),
    CONSTRAINT fk_cita_consultorio FOREIGN KEY (consultorio_id) 
        REFERENCES consultorio(consultorio_id),
    CONSTRAINT chk_cita_fechas CHECK (
        fecha_hora_fin IS NULL OR fecha_hora_fin > fecha_hora_inicio
    )
);

-- TABLA: Diagnósticos (catálogo CIE-10)
CREATE TABLE diagnostico (
    diagnostico_id NUMBER PRIMARY KEY,
    codigo_cie10 VARCHAR2(10) NOT NULL UNIQUE,
    descripcion VARCHAR2(500) NOT NULL,
    categoria VARCHAR2(100),
    gravedad VARCHAR2(20) CHECK (gravedad IN ('Leve', 'Moderado', 'Grave', 'Crítico'))
);

-- RELACIÓN N:M: Cita-Diagnóstico (una cita puede tener múltiples diagnósticos)
CREATE TABLE cita_diagnostico (
    cita_id NUMBER,
    diagnostico_id NUMBER,
    es_principal CHAR(1) DEFAULT 'N',
    observaciones VARCHAR2(500),
    fecha_registro TIMESTAMP DEFAULT SYSTIMESTAMP,
    PRIMARY KEY (cita_id, diagnostico_id),
    CONSTRAINT fk_cd_cita FOREIGN KEY (cita_id) 
        REFERENCES cita_medica(cita_id) ON DELETE CASCADE,
    CONSTRAINT fk_cd_diagnostico FOREIGN KEY (diagnostico_id) 
        REFERENCES diagnostico(diagnostico_id)
);

-- TABLA: Medicamentos
CREATE TABLE medicamento (
    medicamento_id NUMBER PRIMARY KEY,
    codigo VARCHAR2(20) NOT NULL UNIQUE,
    nombre_comercial VARCHAR2(100) NOT NULL,
    nombre_generico VARCHAR2(100) NOT NULL,
    presentacion VARCHAR2(100),
    concentracion VARCHAR2(50),
    via_administracion VARCHAR2(50),
    requiere_receta CHAR(1) DEFAULT 'S',
    precio_unitario NUMBER(10,2)
);

-- TABLA: Prescripciones médicas (relación entre Cita y Medicamentos)
CREATE TABLE prescripcion (
    prescripcion_id NUMBER PRIMARY KEY,
    cita_id NUMBER NOT NULL,
    medicamento_id NUMBER NOT NULL,
    dosis VARCHAR2(100) NOT NULL,
    frecuencia VARCHAR2(100) NOT NULL,
    duracion_dias NUMBER NOT NULL,
    instrucciones_especiales VARCHAR2(500),
    cantidad_total NUMBER NOT NULL,
    fecha_emision DATE DEFAULT SYSDATE,
    CONSTRAINT fk_presc_cita FOREIGN KEY (cita_id) 
        REFERENCES cita_medica(cita_id) ON DELETE CASCADE,
    CONSTRAINT fk_presc_medicamento FOREIGN KEY (medicamento_id) 
        REFERENCES medicamento(medicamento_id)
);

-- TABLA: Laboratorios y estudios
CREATE TABLE tipo_estudio (
    tipo_estudio_id NUMBER PRIMARY KEY,
    codigo VARCHAR2(20) NOT NULL UNIQUE,
    nombre VARCHAR2(150) NOT NULL,
    categoria VARCHAR2(50),
    tiempo_resultado_horas NUMBER,
    requiere_ayuno CHAR(1) DEFAULT 'N',
    costo NUMBER(10,2)
);

-- TABLA: Órdenes de estudios
CREATE TABLE orden_estudio (
    orden_id NUMBER PRIMARY KEY,
    cita_id NUMBER NOT NULL,
    tipo_estudio_id NUMBER NOT NULL,
    fecha_orden DATE DEFAULT SYSDATE,
    fecha_realizado DATE,
    fecha_resultado DATE,
    estado VARCHAR2(30) DEFAULT 'Ordenado' 
        CHECK (estado IN ('Ordenado', 'Programado', 'Realizado', 'Resultados Listos', 'Cancelado')),
    resultado CLOB,
    interpretacion CLOB,
    urgente CHAR(1) DEFAULT 'N',
    CONSTRAINT fk_orden_cita FOREIGN KEY (cita_id) 
        REFERENCES cita_medica(cita_id),
    CONSTRAINT fk_orden_tipo FOREIGN KEY (tipo_estudio_id) 
        REFERENCES tipo_estudio(tipo_estudio_id)
);

-- ============================================================================
-- DATOS DE EJEMPLO: Sistema Hospitalario
-- ============================================================================

-- Especialidades con jerarquía
INSERT INTO especialidad_medica VALUES (1, 'MED-INT', 'Medicina Interna', NULL, 'S', 4);
INSERT INTO especialidad_medica VALUES (2, 'CARDIO', 'Cardiología', 1, 'S', 3);
INSERT INTO especialidad_medica VALUES (3, 'GASTRO', 'Gastroenterología', 1, 'S', 3);
INSERT INTO especialidad_medica VALUES (4, 'CIRUGIA', 'Cirugía General', NULL, 'S', 5);
INSERT INTO especialidad_medica VALUES (5, 'TRAUMA', 'Traumatología', 4, 'S', 2);
INSERT INTO especialidad_medica VALUES (6, 'PEDIATR', 'Pediatría', NULL, 'S', 4);

-- Doctores
INSERT INTO doctor VALUES (1, 'MED-2023-001', 'Roberto', 'Gómez Herrera', 
    DATE '1975-05-15', DATE '2005-03-01', 'Activo');
INSERT INTO doctor VALUES (2, 'MED-2023-002', 'María', 'Fernández López', 
    DATE '1980-08-22', DATE '2010-06-15', 'Activo');
INSERT INTO doctor VALUES (3, 'MED-2023-003', 'Carlos', 'Martínez Silva', 
    DATE '1972-11-30', DATE '2003-01-10', 'Activo');
INSERT INTO doctor VALUES (4, 'MED-2023-004', 'Ana', 'Rodríguez Paz', 
    DATE '1985-03-18', DATE '2015-09-01', 'Activo');

-- Doctor-Especialidad (algunos con múltiples especialidades)
INSERT INTO doctor_especialidad VALUES (1, 1, DATE '2005-01-15', DATE '2025-01-15', 
    'CERT-001', 'Consejo Mexicano de Medicina Interna', 'S');
INSERT INTO doctor_especialidad VALUES (1, 2, DATE '2008-06-20', DATE '2026-06-20', 
    'CERT-002', 'Consejo de Cardiología', 'N');
INSERT INTO doctor_especialidad VALUES (2, 4, DATE '2010-03-10', DATE '2028-03-10', 
    'CERT-003', 'Consejo de Cirugía', 'S');
INSERT INTO doctor_especialidad VALUES (3, 6, DATE '2003-01-15', DATE '2027-01-15', 
    'CERT-004', 'Consejo de Pediatría', 'S');
INSERT INTO doctor_especialidad VALUES (4, 3, DATE '2015-08-01', DATE '2029-08-01', 
    'CERT-005', 'Consejo de Gastroenterología', 'S');

-- Pacientes
INSERT INTO paciente VALUES (1, 'HC-2024-0001', 'Juan', 'Pérez García', 
    DATE '1980-04-12', 'O+', 'M', '555-1001', 'juan.perez@email.com', 
    'Calle Principal 123', 'María Pérez', '555-1002', DATE '2024-01-15', 'Activo');
INSERT INTO paciente VALUES (2, 'HC-2024-0002', 'Laura', 'Sánchez Mora', 
    DATE '1992-07-25', 'A+', 'F', '555-2001', 'laura.sanchez@email.com', 
    'Av. Central 456', 'Pedro Sánchez', '555-2002', DATE '2024-02-20', 'Activo');
INSERT INTO paciente VALUES (3, 'HC-2024-0003', 'Pedro', 'Ramírez Torres', 
    DATE '1965-12-08', 'B+', 'M', '555-3001', 'pedro.ramirez@email.com', 
    'Colonia Norte 789', 'Carmen Ramírez', '555-3002', DATE '2024-03-10', 'Activo');

-- Consultorios
INSERT INTO consultorio VALUES (1, 'C-101', 1, 'Edificio A', 'Consultorio', 1, 
    'Escritorio, camilla, tensiómetro, estetoscopio', 'Disponible');
INSERT INTO consultorio VALUES (2, 'C-102', 1, 'Edificio A', 'Consultorio', 1, 
    'Escritorio, camilla, tensiómetro, estetoscopio', 'Disponible');
INSERT INTO consultorio VALUES (3, 'Q-201', 2, 'Edificio B', 'Quirófano', 2, 
    'Mesa quirúrgica, lámpara cirugía, anestesia', 'Disponible');
INSERT INTO consultorio VALUES (4, 'E-301', 3, 'Edificio C', 'Emergencia', 3, 
    'Equipo de reanimación, desfibrilador, monitor', 'Disponible');

-- Citas médicas
INSERT INTO cita_medica VALUES (1, 1, 1, 1, 
    TIMESTAMP '2024-11-15 09:00:00', TIMESTAMP '2024-11-15 09:05:00', 
    TIMESTAMP '2024-11-15 09:35:00', 'Control de hipertensión arterial', 
    'Control', 'Completada', 'Paciente estable, continuar tratamiento', 500);
    
INSERT INTO cita_medica VALUES (2, 2, 4, 2, 
    TIMESTAMP '2024-11-15 10:00:00', TIMESTAMP '2024-11-15 10:10:00', 
    TIMESTAMP '2024-11-15 10:50:00', 'Dolor abdominal recurrente', 
    'Especializada', 'Completada', 'Se ordena endoscopia', 800);
    
INSERT INTO cita_medica VALUES (3, 3, 3, 1, 
    TIMESTAMP '2024-11-15 11:00:00', NULL, NULL, 
    'Revisión general pediátrica nieto', 'Programada', 'Confirmada', NULL, 400);

-- Diagnósticos
INSERT INTO diagnostico VALUES (1, 'I10', 'Hipertensión esencial (primaria)', 
    'Enfermedades del sistema circulatorio', 'Moderado');
INSERT INTO diagnostico VALUES (2, 'K29.5', 'Gastritis crónica', 
    'Enfermedades del sistema digestivo', 'Leve');
INSERT INTO diagnostico VALUES (3, 'E11.9', 'Diabetes mellitus tipo 2', 
    'Enfermedades endocrinas', 'Moderado');
INSERT INTO diagnostico VALUES (4, 'J06.9', 'Infección aguda de vías respiratorias superiores', 
    'Enfermedades del sistema respiratorio', 'Leve');

-- Cita-Diagnóstico
INSERT INTO cita_diagnostico VALUES (1, 1, 'S', 
    'Presión arterial controlada con medicación actual', SYSTIMESTAMP);
INSERT INTO cita_diagnostico VALUES (1, 3, 'N', 
    'Diabetes tipo 2 compensada', SYSTIMESTAMP);
INSERT INTO cita_diagnostico VALUES (2, 2, 'S', 
    'Gastritis crónica moderada, requiere tratamiento', SYSTIMESTAMP);

-- Medicamentos
INSERT INTO medicamento VALUES (1, 'MED-001', 'Losartán', 'Losartán potásico', 
    'Tabletas', '50mg', 'Oral', 'S', 15.50);
INSERT INTO medicamento VALUES (2, 'MED-002', 'Metformina', 'Metformina clorhidrato', 
    'Tabletas', '850mg', 'Oral', 'S', 12.00);
INSERT INTO medicamento VALUES (3, 'MED-003', 'Omeprazol', 'Omeprazol', 
    'Cápsulas', '20mg', 'Oral', 'S', 8.75);
INSERT INTO medicamento VALUES (4, 'MED-004', 'Ranitidina', 'Ranitidina', 
    'Tabletas', '150mg', 'Oral', 'N', 5.50);

-- Prescripciones
INSERT INTO prescripcion VALUES (1, 1, 1, '1 tableta', 
    'Cada 24 horas', 30, 'Tomar en ayunas', 30, DATE '2024-11-15');
INSERT INTO prescripcion VALUES (2, 1, 2, '1 tableta', 
    'Cada 12 horas con alimentos', 30, 'Tomar con las comidas', 60, DATE '2024-11-15');
INSERT INTO prescripcion VALUES (3, 2, 3, '1 cápsula', 
    'Cada 24 horas en ayunas', 14, 'Tomar 30 minutos antes del desayuno', 14, DATE '2024-11-15');

-- Tipos de estudio
INSERT INTO tipo_estudio VALUES (1, 'LAB-001', 'Biometría Hemática Completa', 
    'Hematología', 4, 'N', 150);
INSERT INTO tipo_estudio VALUES (2, 'LAB-002', 'Perfil Lipídico', 
    'Bioquímica', 6, 'S', 200);
INSERT INTO tipo_estudio VALUES (3, 'LAB-003', 'Glucosa en Ayuno', 
    'Bioquímica', 2, 'S', 80);
INSERT INTO tipo_estudio VALUES (4, 'ENDO-001', 'Endoscopia Digestiva Alta', 
    'Endoscopia', 24, 'S', 3500);

-- Órdenes de estudio
INSERT INTO orden_estudio VALUES (1, 1, 2, DATE '2024-11-15', 
    DATE '2024-11-16', DATE '2024-11-16', 'Resultados Listos', 
    'Colesterol total: 220 mg/dL, LDL: 140 mg/dL, HDL: 45 mg/dL, Triglicéridos: 180 mg/dL', 
    'Dislipidemia mixta, requiere ajuste de dieta', 'N');
    
INSERT INTO orden_estudio VALUES (2, 1, 3, DATE '2024-11-15', 
    DATE '2024-11-16', DATE '2024-11-16', 'Resultados Listos', 
    'Glucosa: 128 mg/dL', 'Ligeramente elevada, vigilar', 'N');
    
INSERT INTO orden_estudio VALUES (3, 2, 4, DATE '2024-11-15', 
    NULL, NULL, 'Programado', NULL, NULL, 'N');

-- ============================================================================
-- CASO DE ESTUDIO 2: SISTEMA BANCARIO AVANZADO
-- ============================================================================
-- Demuestra: Relaciones temporales, históricos, agregaciones, y auditoría

-- TABLA: Sucursales bancarias (jerarquía regional)
CREATE TABLE sucursal (
    sucursal_id NUMBER PRIMARY KEY,
    codigo VARCHAR2(10) NOT NULL UNIQUE,
    nombre VARCHAR2(100) NOT NULL,
    direccion VARCHAR2(300),
    ciudad VARCHAR2(100),
    region VARCHAR2(50),
    sucursal_matriz_id NUMBER, -- Relación recursiva
    fecha_apertura DATE NOT NULL,
    estado VARCHAR2(20) DEFAULT 'Activa' 
        CHECK (estado IN ('Activa', 'Temporal Cerrada', 'Cerrada Permanente')),
    CONSTRAINT fk_suc_matriz FOREIGN KEY (sucursal_matriz_id) 
        REFERENCES sucursal(sucursal_id)
);

-- TABLA: Clientes con clasificación
CREATE TABLE cliente_banco (
    cliente_id NUMBER PRIMARY KEY,
    numero_cliente VARCHAR2(20) NOT NULL UNIQUE,
    tipo_persona VARCHAR2(10) CHECK (tipo_persona IN ('Física', 'Moral')),
    nombre_completo VARCHAR2(200) NOT NULL,
    rfc VARCHAR2(13) NOT NULL UNIQUE,
    fecha_nacimiento DATE, -- Solo para personas físicas
    fecha_alta DATE DEFAULT SYSDATE,
    sucursal_alta_id NUMBER NOT NULL,
    clasificacion VARCHAR2(20) DEFAULT 'Regular' 
        CHECK (clasificacion IN ('Regular', 'Preferente', 'Premium', 'Corporativo')),
    estado VARCHAR2(20) DEFAULT 'Activo' 
        CHECK (estado IN ('Activo', 'Suspendido', 'Bloqueado', 'Cerrado')),
    CONSTRAINT fk_cliente_sucursal FOREIGN KEY (sucursal_alta_id) 
        REFERENCES sucursal(sucursal_id)
);

-- TABLA: Tipos de cuenta
CREATE TABLE tipo_cuenta (
    tipo_cuenta_id NUMBER PRIMARY KEY,
    codigo VARCHAR2(20) NOT NULL UNIQUE,
    nombre VARCHAR2(100) NOT NULL,
    descripcion VARCHAR2(500),
    tasa_interes_anual NUMBER(5,4), -- Para cuentas de ahorro
    saldo_minimo NUMBER(12,2) DEFAULT 0,
    permite_sobregiro CHAR(1) DEFAULT 'N',
    limite_sobregiro NUMBER(12,2),
    comision_manejo_mensual NUMBER(8,2) DEFAULT 0
);

-- TABLA: Cuentas bancarias
CREATE TABLE cuenta_bancaria (
    cuenta_id NUMBER PRIMARY KEY,
    numero_cuenta VARCHAR2(20) NOT NULL UNIQUE,
    tipo_cuenta_id NUMBER NOT NULL,
    cliente_id NUMBER NOT NULL,
    sucursal_id NUMBER NOT NULL,
    fecha_apertura DATE DEFAULT SYSDATE,
    fecha_cierre DATE,
    saldo_actual NUMBER(15,2) DEFAULT 0,
    saldo_bloqueado NUMBER(15,2) DEFAULT 0, -- Fondos retenidos
    estado VARCHAR2(20) DEFAULT 'Activa' 
        CHECK (estado IN ('Activa', 'Inactiva', 'Bloqueada', 'Cerrada')),
    CONSTRAINT fk_cuenta_tipo FOREIGN KEY (tipo_cuenta_id) 
        REFERENCES tipo_cuenta(tipo_cuenta_id),
    CONSTRAINT fk_cuenta_cliente FOREIGN KEY (cliente_id) 
        REFERENCES cliente_banco(cliente_id),
    CONSTRAINT fk_cuenta_sucursal FOREIGN KEY (sucursal_id) 
        REFERENCES sucursal(sucursal_id),
    CONSTRAINT chk_saldo_positivo CHECK (saldo_actual >= 0 OR saldo_actual IS NULL)
);

-- RELACIÓN N:M: Cotitulares (una cuenta puede tener múltiples titulares)
CREATE TABLE cuenta_titular (
    cuenta_id NUMBER,
    cliente_id NUMBER,
    tipo_titularidad VARCHAR2(20) DEFAULT 'Titular' 
        CHECK (tipo_titularidad IN ('Titular', 'Cotitular', 'Beneficiario', 'Autorizado')),
    fecha_alta DATE DEFAULT SYSDATE,
    fecha_baja DATE,
    porcentaje_propiedad NUMBER(5,2), -- Para beneficiarios
    puede_retirar CHAR(1) DEFAULT 'S',
    puede_depositar CHAR(1) DEFAULT 'S',
    limite_transaccion NUMBER(12,2),
    PRIMARY KEY (cuenta_id, cliente_id, fecha_alta),
    CONSTRAINT fk_ct_cuenta FOREIGN KEY (cuenta_id) 
        REFERENCES cuenta_bancaria(cuenta_id),
    CONSTRAINT fk_ct_cliente FOREIGN KEY (cliente_id) 
        REFERENCES cliente_banco(cliente_id)
);

-- TABLA: Tipos de transacción
CREATE TABLE tipo_transaccion (
    tipo_transaccion_id NUMBER PRIMARY KEY,
    codigo VARCHAR2(20) NOT NULL UNIQUE,
    nombre VARCHAR2(100) NOT NULL,
    categoria VARCHAR2(50) CHECK (categoria IN ('Débito', 'Crédito', 'Transferencia', 'Servicio')),
    afecta_saldo CHAR(1) DEFAULT 'S',
    requiere_autorizacion CHAR(1) DEFAULT 'N',
    comision NUMBER(8,2) DEFAULT 0
);

-- TABLA: Transacciones (histórico completo con auditoría)
CREATE TABLE transaccion (
    transaccion_id NUMBER PRIMARY KEY,
    numero_transaccion VARCHAR2(30) NOT NULL UNIQUE,
    tipo_transaccion_id NUMBER NOT NULL,
    cuenta_origen_id NUMBER,
    cuenta_destino_id NUMBER,
    monto NUMBER(15,2) NOT NULL,
    comision NUMBER(8,2) DEFAULT 0,
    monto_total NUMBER(15,2) GENERATED ALWAYS AS (monto + comision) VIRTUAL,
    fecha_hora TIMESTAMP DEFAULT SYSTIMESTAMP,
    fecha_valor DATE, -- Fecha en que se hace efectiva
    descripcion VARCHAR2(500),
    referencia VARCHAR2(100),
    sucursal_id NUMBER,
    usuario_registro VARCHAR2(50),
    canal VARCHAR2(30) CHECK (canal IN ('Ventanilla', 'Cajero', 'Internet', 'Móvil', 'Teléfono')),
    estado VARCHAR2(30) DEFAULT 'Completada' 
        CHECK (estado IN ('Pendiente', 'Procesando', 'Completada', 'Rechazada', 'Reversada')),
    saldo_anterior_origen NUMBER(15,2),
    saldo_nuevo_origen NUMBER(15,2),
    saldo_anterior_destino NUMBER(15,2),
    saldo_nuevo_destino NUMBER(15,2),
    CONSTRAINT fk_trans_tipo FOREIGN KEY (tipo_transaccion_id) 
        REFERENCES tipo_transaccion(tipo_transaccion_id),
    CONSTRAINT fk_trans_origen FOREIGN KEY (cuenta_origen_id) 
        REFERENCES cuenta_bancaria(cuenta_id),
    CONSTRAINT fk_trans_destino FOREIGN KEY (cuenta_destino_id) 
        REFERENCES cuenta_bancaria(cuenta_id),
    CONSTRAINT fk_trans_sucursal FOREIGN KEY (sucursal_id) 
        REFERENCES sucursal(sucursal_id),
    CONSTRAINT chk_monto_positivo CHECK (monto > 0),
    CONSTRAINT chk_cuentas_diferentes CHECK (
        cuenta_origen_id IS NULL OR cuenta_destino_id IS NULL OR 
        cuenta_origen_id != cuenta_destino_id
    )
);

-- TABLA: Productos financieros (préstamos, inversiones, etc.)
CREATE TABLE producto_financiero (
    producto_id NUMBER PRIMARY KEY,
    codigo VARCHAR2(20) NOT NULL UNIQUE,
    nombre VARCHAR2(100) NOT NULL,
    tipo VARCHAR2(50) CHECK (tipo IN ('Préstamo Personal', 'Préstamo Hipotecario', 
        'Préstamo Automotriz', 'Tarjeta Crédito', 'Inversión', 'Seguro')),
    tasa_interes_anual NUMBER(6,4),
    plazo_meses NUMBER,
    monto_minimo NUMBER(12,2),
    monto_maximo NUMBER(15,2),
    requiere_garantia CHAR(1) DEFAULT 'N',
    descripcion VARCHAR2(1000)
);

-- RELACIÓN N:M: Cliente-Producto (un cliente puede tener múltiples productos)
CREATE TABLE cliente_producto (
    cliente_producto_id NUMBER PRIMARY KEY,
    cliente_id NUMBER NOT NULL,
    producto_id NUMBER NOT NULL,
    numero_contrato VARCHAR2(30) NOT NULL UNIQUE,
    cuenta_cargo_id NUMBER, -- Cuenta de donde se cobran las cuotas
    fecha_inicio DATE NOT NULL,
    fecha_vencimiento DATE,
    monto_original NUMBER(15,2) NOT NULL,
    saldo_actual NUMBER(15,2) NOT NULL,
    tasa_interes_aplicada NUMBER(6,4),
    plazo_meses NUMBER,
    pago_mensual NUMBER(12,2),
    dia_pago NUMBER CHECK (dia_pago BETWEEN 1 AND 31),
    estado VARCHAR2(30) DEFAULT 'Activo' 
        CHECK (estado IN ('Activo', 'Al Corriente', 'Vencido', 'Liquidado', 'Cancelado')),
    CONSTRAINT fk_cp_cliente FOREIGN KEY (cliente_id) 
        REFERENCES cliente_banco(cliente_id),
    CONSTRAINT fk_cp_producto FOREIGN KEY (producto_id) 
        REFERENCES producto_financiero(producto_id),
    CONSTRAINT fk_cp_cuenta FOREIGN KEY (cuenta_cargo_id) 
        REFERENCES cuenta_bancaria(cuenta_id)
);

-- TABLA: Pagos de productos financieros (histórico)
CREATE TABLE pago_producto (
    pago_id NUMBER PRIMARY KEY,
    cliente_producto_id NUMBER NOT NULL,
    numero_pago NUMBER NOT NULL, -- Número de cuota
    fecha_vencimiento DATE NOT NULL,
    fecha_pago DATE,
    monto_programado NUMBER(12,2) NOT NULL,
    monto_capital NUMBER(12,2) NOT NULL,
    monto_interes NUMBER(12,2) NOT NULL,
    monto_pagado NUMBER(12,2),
    monto_mora NUMBER(12,2) DEFAULT 0,
    transaccion_id NUMBER, -- Referencia a la transacción
    estado VARCHAR2(30) DEFAULT 'Pendiente'
        CHECK (estado IN ('Pendiente', 'Pagado', 'Vencido', 'Pagado con Mora')),
    CONSTRAINT fk_pago_cp FOREIGN KEY (cliente_producto_id) 
        REFERENCES cliente_producto(cliente_producto_id),
    CONSTRAINT fk_pago_trans FOREIGN KEY (transaccion_id) 
        REFERENCES transaccion(transaccion_id)
);

-- TABLA: Garantías (para productos que las requieren)
CREATE TABLE garantia (
    garantia_id NUMBER PRIMARY KEY,
    cliente_producto_id NUMBER NOT NULL,
    tipo VARCHAR2(50) CHECK (tipo IN ('Inmueble', 'Vehículo', 'Inversión', 'Aval', 'Otro')),
    descripcion VARCHAR2(500),
    valor_estimado NUMBER(15,2),
    fecha_valuacion DATE,
    documento_soporte VARCHAR2(200),
    estado VARCHAR2(30) DEFAULT 'Vigente'
        CHECK (estado IN ('Vigente', 'Liberada', 'Ejecutada')),
    CONSTRAINT fk_gar_producto FOREIGN KEY (cliente_producto_id) 
        REFERENCES cliente_producto(cliente_producto_id)
);

-- ============================================================================
-- DATOS DE EJEMPLO: Sistema Bancario
-- ============================================================================

-- Sucursales con jerarquía
INSERT INTO sucursal VALUES (1, 'MAT-001', 'Matriz Central', 'Av. Principal 1000', 
    'Ciudad de México', 'Centro', NULL, DATE '1980-01-01', 'Activa');
INSERT INTO sucursal VALUES (2, 'SUC-001', 'Sucursal Zona Norte', 'Calle Norte 500', 
    'Monterrey', 'Norte', 1, DATE '1990-05-15', 'Activa');
INSERT INTO sucursal VALUES (3, 'SUC-002', 'Sucursal Zona Sur', 'Av. Sur 300', 
    'Guadalajara', 'Occidente', 1, DATE '1992-08-20', 'Activa');
INSERT INTO sucursal VALUES (4, 'SUC-003', 'Sucursal Plaza Comercial', 'Plaza Centro Local 10', 
    'Monterrey', 'Norte', 2, DATE '2010-03-10', 'Activa');

-- Clientes
INSERT INTO cliente_banco VALUES (1, 'CLI-00001', 'Física', 
    'Roberto Carlos Méndez García', 'MEGR800515HM2', DATE '1980-05-15', 
    DATE '2015-01-10', 1, 'Premium', 'Activo');
INSERT INTO cliente_banco VALUES (2, 'CLI-00002', 'Física', 
    'María Elena Torres Sánchez', 'TOSM900722MF5', DATE '1990-07-22', 
    DATE '2018-03-15', 2, 'Preferente', 'Activo');
INSERT INTO cliente_banco VALUES (3, 'CLI-00003', 'Moral', 
    'Tecnología Avanzada S.A. de C.V.', 'TAV950630KL8', NULL, 
    DATE '2010-06-30', 1, 'Corporativo', 'Activo');
INSERT INTO cliente_banco VALUES (4, 'CLI-00004', 'Física', 
    'Luis Fernando Ramírez Ortiz', 'RAOL850312HM9', DATE '1985-03-12', 
    DATE '2020-09-05', 3, 'Regular', 'Activo');

-- Tipos de cuenta
INSERT INTO tipo_cuenta VALUES (1, 'CTA-AHO', 'Cuenta de Ahorro', 
    'Cuenta de ahorro con intereses mensuales', 0.02, 1000, 'N', NULL, 50);
INSERT INTO tipo_cuenta VALUES (2, 'CTA-CHE', 'Cuenta de Cheques', 
    'Cuenta corriente con chequera', 0, 5000, 'S', 10000, 100);
INSERT INTO tipo_cuenta VALUES (3, 'CTA-INV', 'Cuenta de Inversión', 
    'Cuenta para inversiones a plazo', 0.065, 50000, 'N', NULL, 0);
INSERT INTO tipo_cuenta VALUES (4, 'CTA-NOM', 'Cuenta Nómina', 
    'Cuenta para depósito de nómina', 0.015, 0, 'N', NULL, 0);

-- Cuentas bancarias
INSERT INTO cuenta_bancaria VALUES (1, '1234567890', 2, 1, 1, 
    DATE '2015-01-10', NULL, 125000.00, 0, 'Activa');
INSERT INTO cuenta_bancaria VALUES (2, '2345678901', 1, 1, 1, 
    DATE '2015-01-10', NULL, 85000.00, 0, 'Activa');
INSERT INTO cuenta_bancaria VALUES (3, '3456789012', 2, 2, 2, 
    DATE '2018-03-15', NULL, 45000.00, 0, 'Activa');
INSERT INTO cuenta_bancaria VALUES (4, '4567890123', 3, 3, 1, 
    DATE '2010-06-30', NULL, 950000.00, 0, 'Activa');
INSERT INTO cuenta_bancaria VALUES (5, '5678901234', 1, 4, 3, 
    DATE '2020-09-05', NULL, 12000.00, 0, 'Activa');

-- Cotitulares (cuenta empresarial con múltiples autorizados)
INSERT INTO cuenta_titular VALUES (4, 3, 'Titular', DATE '2010-06-30', NULL, 100, 'S', 'S', NULL);
INSERT INTO cuenta_titular VALUES (1, 1, 'Titular', DATE '2015-01-10', NULL, 100, 'S', 'S', NULL);

-- Tipos de transacción
INSERT INTO tipo_transaccion VALUES (1, 'DEP-VEN', 'Depósito en Ventanilla', 'Crédito', 'S', 'N', 0);
INSERT INTO tipo_transaccion VALUES (2, 'RET-VEN', 'Retiro en Ventanilla', 'Débito', 'S', 'N', 0);
INSERT INTO tipo_transaccion VALUES (3, 'RET-ATM', 'Retiro en Cajero', 'Débito', 'S', 'N', 15);
INSERT INTO tipo_transaccion VALUES (4, 'TRF-INT', 'Transferencia Interna', 'Transferencia', 'S', 'N', 0);
INSERT INTO tipo_transaccion VALUES (5, 'TRF-EXT', 'Transferencia Interbancaria', 'Transferencia', 'S', 'S', 35);
INSERT INTO tipo_transaccion VALUES (6, 'PAG-SER', 'Pago de Servicios', 'Débito', 'S', 'N', 8);
INSERT INTO tipo_transaccion VALUES (7, 'COM-MAN', 'Comisión por Manejo', 'Servicio', 'S', 'N', 0);

-- Transacciones (crear secuencia primero)
CREATE SEQUENCE seq_transaccion START WITH 1 INCREMENT BY 1;

-- Depósito inicial
INSERT INTO transaccion VALUES (seq_transaccion.NEXTVAL, 'TRX-2024-000001', 1, 
    NULL, 1, 50000, 0, TIMESTAMP '2024-01-10 09:15:00', DATE '2024-01-10',
    'Depósito inicial apertura cuenta', NULL, 1, 'EMPLEADO01', 'Ventanilla', 
    'Completada', NULL, NULL, 0, 50000);

-- Transferencia entre cuentas
INSERT INTO transaccion VALUES (seq_transaccion.NEXTVAL, 'TRX-2024-000002', 4, 
    1, 2, 10000, 0, TIMESTAMP '2024-02-15 14:30:00', DATE '2024-02-15',
    'Transferencia a cuenta de ahorro', 'REF-12345', 1, 'CLI-00001', 'Internet', 
    'Completada', 60000, 50000, 75000, 85000);

-- Retiro en cajero
INSERT INTO transaccion VALUES (seq_transaccion.NEXTVAL, 'TRX-2024-000003', 3, 
    3, NULL, 2000, 15, TIMESTAMP '2024-03-20 18:45:00', DATE '2024-03-20',
    'Retiro en cajero automático', NULL, 2, 'CLI-00002', 'Cajero', 
    'Completada', 47000, 44985, NULL, NULL);

-- Pago de servicios
INSERT INTO transaccion VALUES (seq_transaccion.NEXTVAL, 'TRX-2024-000004', 6, 
    1, NULL, 1500, 8, TIMESTAMP '2024-04-05 10:20:00', DATE '2024-04-05',
    'Pago de luz - CFE', '987654321', NULL, 'CLI-00001', 'Móvil', 
    'Completada', 50000, 48492, NULL, NULL);

-- Transferencia interbancaria
INSERT INTO transaccion VALUES (seq_transaccion.NEXTVAL, 'TRX-2024-000005', 5, 
    4, NULL, 25000, 35, TIMESTAMP '2024-05-12 11:00:00', DATE '2024-05-13',
    'Pago a proveedor', 'SPEI-789456', 1, 'EMPLEADO03', 'Ventanilla', 
    'Completada', 950000, 924965, NULL, NULL);

-- Productos financieros
INSERT INTO producto_financiero VALUES (1, 'PRES-PER', 'Préstamo Personal', 
    'Préstamo Personal', 0.18, 48, 5000, 300000, 'N', 
    'Préstamo personal sin garantía hasta 48 meses');
INSERT INTO producto_financiero VALUES (2, 'PRES-HIP', 'Crédito Hipotecario', 
    'Préstamo Hipotecario', 0.10, 240, 500000, 5000000, 'S', 
    'Crédito para adquisición de vivienda hasta 20 años');
INSERT INTO producto_financiero VALUES (3, 'PRES-AUT', 'Crédito Automotriz', 
    'Préstamo Automotriz', 0.14, 60, 100000, 800000, 'S', 
    'Financiamiento de vehículos nuevos y seminuevos');
INSERT INTO producto_financiero VALUES (4, 'TDC-CLA', 'Tarjeta de Crédito Clásica', 
    'Tarjeta Crédito', 0.36, NULL, 5000, 50000, 'N', 
    'Tarjeta de crédito con beneficios básicos');

-- Cliente-Producto (crear secuencia)
CREATE SEQUENCE seq_cliente_producto START WITH 1 INCREMENT BY 1;

-- Roberto tiene un préstamo personal
INSERT INTO cliente_producto VALUES (seq_cliente_producto.NEXTVAL, 1, 1, 
    'CONT-PRES-2022-001', 1, DATE '2022-06-15', DATE '2026-06-15',
    150000, 95000, 0.18, 48, 4275.50, 15, 'Al Corriente');

-- María tiene un crédito automotriz
INSERT INTO cliente_producto VALUES (seq_cliente_producto.NEXTVAL, 2, 3, 
    'CONT-AUTO-2023-015', 3, DATE '2023-03-01', DATE '2028-03-01',
    350000, 285000, 0.14, 60, 8150.25, 5, 'Al Corriente');

-- Empresa tiene crédito hipotecario (para oficinas)
INSERT INTO cliente_producto VALUES (seq_cliente_producto.NEXTVAL, 3, 2, 
    'CONT-HIP-2020-008', 4, DATE '2020-08-01', DATE '2040-08-01',
    3500000, 3150000, 0.10, 240, 33726.35, 1, 'Al Corriente');

-- Luis tiene tarjeta de crédito
INSERT INTO cliente_producto VALUES (seq_cliente_producto.NEXTVAL, 4, 4, 
    'TDC-2021-12345', 5, DATE '2021-01-10', NULL,
    30000, 18500, 0.36, NULL, 0, 10, 'Activo');

-- Pagos de productos (crear secuencia)
CREATE SEQUENCE seq_pago START WITH 1 INCREMENT BY 1;

-- Pagos del préstamo personal de Roberto (últimos 3 meses)
INSERT INTO pago_producto VALUES (seq_pago.NEXTVAL, 1, 27, 
    DATE '2024-09-15', DATE '2024-09-15', 4275.50, 3100.50, 1175.00, 4275.50, 0, NULL, 'Pagado');
INSERT INTO pago_producto VALUES (seq_pago.NEXTVAL, 1, 28, 
    DATE '2024-10-15', DATE '2024-10-14', 4275.50, 3145.75, 1129.75, 4275.50, 0, NULL, 'Pagado');
INSERT INTO pago_producto VALUES (seq_pago.NEXTVAL, 1, 29, 
    DATE '2024-11-15', NULL, 4275.50, 3191.80, 1083.70, NULL, 0, NULL, 'Pendiente');

-- Garantías
INSERT INTO garantia VALUES (1, 2, 'Vehículo', 
    'Toyota Corolla 2023, Placas ABC-123-D', 380000, DATE '2023-03-01', 
    'Factura original y tarjeta circulación', 'Vigente');
INSERT INTO garantia VALUES (2, 3, 'Inmueble', 
    'Edificio comercial Av. Tecnología #500, 800m2', 4500000, DATE '2020-07-15', 
    'Escritura pública 12345', 'Vigente');

-- ============================================================================
-- CASO DE ESTUDIO 3: SISTEMA DE E-COMMERCE MULTINIVEL
-- ============================================================================
-- Demuestra: Catálogos jerárquicos, inventario, órdenes complejas, logística

-- TABLA: Categorías de productos (jerarquía multinivel)
CREATE TABLE categoria (
    categoria_id NUMBER PRIMARY KEY,
    codigo VARCHAR2(20) NOT NULL UNIQUE,
    nombre VARCHAR2(100) NOT NULL,
    descripcion VARCHAR2(500),
    categoria_padre_id NUMBER,
    nivel NUMBER NOT NULL,
    ruta_completa VARCHAR2(500), -- Ej: "Electrónica > Computación > Laptops"
    orden_display NUMBER,
    icono VARCHAR2(100),
    activo CHAR(1) DEFAULT 'S',
    CONSTRAINT fk_cat_padre FOREIGN KEY (categoria_padre_id) 
        REFERENCES categoria(categoria_id)
);

-- TABLA: Marcas
CREATE TABLE marca (
    marca_id NUMBER PRIMARY KEY,
    codigo VARCHAR2(20) NOT NULL UNIQUE,
    nombre VARCHAR2(100) NOT NULL,
    pais_origen VARCHAR2(50),
    sitio_web VARCHAR2(200),
    activo CHAR(1) DEFAULT 'S'
);

-- TABLA: Proveedores
CREATE TABLE proveedor (
    proveedor_id NUMBER PRIMARY KEY,
    codigo VARCHAR2(20) NOT NULL UNIQUE,
    razon_social VARCHAR2(200) NOT NULL,
    rfc VARCHAR2(13) NOT NULL UNIQUE,
    contacto_nombre VARCHAR2(100),
    contacto_email VARCHAR2(100),
    contacto_telefono VARCHAR2(20),
    direccion VARCHAR2(300),
    ciudad VARCHAR2(100),
    calificacion NUMBER(3,2) CHECK (calificacion BETWEEN 0 AND 5),
    dias_credito NUMBER DEFAULT 0,
    activo CHAR(1) DEFAULT 'S'
);

-- TABLA: Productos (catálogo maestro)
CREATE TABLE producto (
    producto_id NUMBER PRIMARY KEY,
    sku VARCHAR2(50) NOT NULL UNIQUE,
    nombre VARCHAR2(200) NOT NULL,
    descripcion_corta VARCHAR2(500),
    descripcion_larga CLOB,
    categoria_id NUMBER NOT NULL,
    marca_id NUMBER,
    proveedor_principal_id NUMBER,
    precio_compra NUMBER(12,2),
    precio_venta NUMBER(12,2) NOT NULL,
    precio_oferta NUMBER(12,2),
    porcentaje_descuento NUMBER(5,2),
    peso_kg NUMBER(8,3),
    dimensiones_cm VARCHAR2(50), -- Ej: "30x20x15"
    requiere_refrigeracion CHAR(1) DEFAULT 'N',
    es_fragil CHAR(1) DEFAULT 'N',
    stock_minimo NUMBER DEFAULT 10,
    stock_maximo NUMBER DEFAULT 1000,
    punto_reorden NUMBER DEFAULT 20,
    fecha_alta DATE DEFAULT SYSDATE,
    activo CHAR(1) DEFAULT 'S',
    CONSTRAINT fk_prod_categoria FOREIGN KEY (categoria_id) 
        REFERENCES categoria(categoria_id),
    CONSTRAINT fk_prod_marca FOREIGN KEY (marca_id) 
        REFERENCES marca(marca_id),
    CONSTRAINT fk_prod_proveedor FOREIGN KEY (proveedor_principal_id) 
        REFERENCES proveedor(proveedor_id),
    CONSTRAINT chk_precio_venta CHECK (precio_venta > 0),
    CONSTRAINT chk_precio_oferta CHECK (precio_oferta IS NULL OR precio_oferta < precio_venta)
);

-- TABLA: Variantes de producto (ej: tallas, colores)
CREATE TABLE atributo_variante (
    atributo_id NUMBER PRIMARY KEY,
    nombre VARCHAR2(50) NOT NULL UNIQUE, -- Ej: "Color", "Talla", "Capacidad"
    tipo VARCHAR2(20) CHECK (tipo IN ('Color', 'Talla', 'Capacidad', 'Material', 'Otro'))
);

CREATE TABLE valor_atributo (
    valor_id NUMBER PRIMARY KEY,
    atributo_id NUMBER NOT NULL,
    valor VARCHAR2(50) NOT NULL, -- Ej: "Rojo", "M", "128GB"
    codigo_hex VARCHAR2(7), -- Para colores: "#FF0000"
    orden NUMBER,
    CONSTRAINT fk_valor_atributo FOREIGN KEY (atributo_id) 
        REFERENCES atributo_variante(atributo_id),
    CONSTRAINT uk_atributo_valor UNIQUE (atributo_id, valor)
);

-- TABLA: SKUs específicos con variantes
CREATE TABLE producto_variante (
    variante_id NUMBER PRIMARY KEY,
    producto_id NUMBER NOT NULL,
    sku_variante VARCHAR2(50) NOT NULL UNIQUE,
    nombre_variante VARCHAR2(200),
    ajuste_precio NUMBER(10,2) DEFAULT 0, -- Diferencia de precio respecto al base
    codigo_barras VARCHAR2(20) UNIQUE,
    activo CHAR(1) DEFAULT 'S',
    CONSTRAINT fk_var_producto FOREIGN KEY (producto_id) 
        REFERENCES producto(producto_id) ON DELETE CASCADE
);

-- RELACIÓN N:M: Variante con sus atributos específicos
CREATE TABLE variante_atributo (
    variante_id NUMBER,
    valor_id NUMBER,
    PRIMARY KEY (variante_id, valor_id),
    CONSTRAINT fk_va_variante FOREIGN KEY (variante_id) 
        REFERENCES producto_variante(variante_id) ON DELETE CASCADE,
    CONSTRAINT fk_va_valor FOREIGN KEY (valor_id) 
        REFERENCES valor_atributo(valor_id)
);

-- TABLA: Almacenes/Bodegas
CREATE TABLE almacen (
    almacen_id NUMBER PRIMARY KEY,
    codigo VARCHAR2(20) NOT NULL UNIQUE,
    nombre VARCHAR2(100) NOT NULL,
    tipo VARCHAR2(30) CHECK (tipo IN ('Principal', 'Regional', 'Tránsito', 'Devoluciones')),
    direccion VARCHAR2(300),
    ciudad VARCHAR2(100),
    capacidad_m3 NUMBER(10,2),
    activo CHAR(1) DEFAULT 'S'
);

-- TABLA: Inventario por almacén y variante
CREATE TABLE inventario (
    inventario_id NUMBER PRIMARY KEY,
    almacen_id NUMBER NOT NULL,
    variante_id NUMBER NOT NULL,
    cantidad_disponible NUMBER DEFAULT 0 CHECK (cantidad_disponible >= 0),
    cantidad_reservada NUMBER DEFAULT 0 CHECK (cantidad_reservada >= 0),
    cantidad_en_transito NUMBER DEFAULT 0 CHECK (cantidad_en_transito >= 0),
    ubicacion_fisica VARCHAR2(50), -- Ej: "Pasillo A, Rack 5, Nivel 3"
    fecha_ultima_entrada DATE,
    fecha_ultimo_movimiento DATE,
    CONSTRAINT fk_inv_almacen FOREIGN KEY (almacen_id) 
        REFERENCES almacen(almacen_id),
    CONSTRAINT fk_inv_variante FOREIGN KEY (variante_id) 
        REFERENCES producto_variante(variante_id),
    CONSTRAINT uk_almacen_variante UNIQUE (almacen_id, variante_id)
);

-- TABLA: Movimientos de inventario (histórico completo)
CREATE TABLE movimiento_inventario (
    movimiento_id NUMBER PRIMARY KEY,
    inventario_id NUMBER NOT NULL,
    tipo_movimiento VARCHAR2(30) CHECK (tipo_movimiento IN (
        'Entrada Compra', 'Salida Venta', 'Transferencia Entrada', 
        'Transferencia Salida', 'Ajuste Positivo', 'Ajuste Negativo', 
        'Devolución Cliente', 'Devolución Proveedor', 'Merma')),
    cantidad NUMBER NOT NULL,
    cantidad_antes NUMBER NOT NULL,
    cantidad_despues NUMBER NOT NULL,
    fecha_hora TIMESTAMP DEFAULT SYSTIMESTAMP,
    usuario VARCHAR2(50),
    referencia VARCHAR2(100), -- Orden compra, venta, etc
    notas VARCHAR2(500),
    CONSTRAINT fk_mov_inventario FOREIGN KEY (inventario_id) 
        REFERENCES inventario(inventario_id)
);

-- TABLA: Clientes
CREATE TABLE cliente (
    cliente_id NUMBER PRIMARY KEY,
    email VARCHAR2(100) NOT NULL UNIQUE,
    password_hash VARCHAR2(200) NOT NULL,
    nombres VARCHAR2(100) NOT NULL,
    apellidos VARCHAR2(100) NOT NULL,
    telefono VARCHAR2(20),
    fecha_nacimiento DATE,
    fecha_registro TIMESTAMP DEFAULT SYSTIMESTAMP,
    tipo_cliente VARCHAR2(20) DEFAULT 'Regular' 
        CHECK (tipo_cliente IN ('Regular', 'Frecuente', 'VIP', 'Mayorista')),
    acepta_marketing CHAR(1) DEFAULT 'N',
    estado VARCHAR2(20) DEFAULT 'Activo' 
        CHECK (estado IN ('Activo', 'Suspendido', 'Bloqueado')),
    total_gastado NUMBER(15,2) DEFAULT 0,
    total_ordenes NUMBER DEFAULT 0
);

-- TABLA: Direcciones de clientes (1:N)
CREATE TABLE direccion_cliente (
    direccion_id NUMBER PRIMARY KEY,
    cliente_id NUMBER NOT NULL,
    alias VARCHAR2(50), -- Ej: "Casa", "Oficina"
    nombre_contacto VARCHAR2(200),
    telefono VARCHAR2(20),
    calle VARCHAR2(200) NOT NULL,
    numero_exterior VARCHAR2(20),
    numero_interior VARCHAR2(20),
    colonia VARCHAR2(100),
    ciudad VARCHAR2(100) NOT NULL,
    estado VARCHAR2(100) NOT NULL,
    codigo_postal VARCHAR2(10) NOT NULL,
    pais VARCHAR2(50) DEFAULT 'México',
    referencia VARCHAR2(300),
    es_principal CHAR(1) DEFAULT 'N',
    es_facturacion CHAR(1) DEFAULT 'N',
    CONSTRAINT fk_dir_cliente FOREIGN KEY (cliente_id) 
        REFERENCES cliente(cliente_id) ON DELETE CASCADE
);

-- TABLA: Métodos de pago del cliente
CREATE TABLE metodo_pago_cliente (
    metodo_pago_id NUMBER PRIMARY KEY,
    cliente_id NUMBER NOT NULL,
    tipo VARCHAR2(30) CHECK (tipo IN ('Tarjeta Crédito', 'Tarjeta Débito', 'PayPal', 'Transferencia')),
    ultimos_4_digitos VARCHAR2(4),
    nombre_titular VARCHAR2(100),
    fecha_expiracion VARCHAR2(7), -- MM/YYYY
    es_principal CHAR(1) DEFAULT 'N',
    activo CHAR(1) DEFAULT 'S',
    CONSTRAINT fk_mp_cliente FOREIGN KEY (cliente_id) 
        REFERENCES cliente(cliente_id) ON DELETE CASCADE
);

-- TABLA: Carritos de compra (temporal antes de orden)
CREATE TABLE carrito (
    carrito_id NUMBER PRIMARY KEY,
    cliente_id NUMBER,
    sesion_id VARCHAR2(100), -- Para usuarios no registrados
    fecha_creacion TIMESTAMP DEFAULT SYSTIMESTAMP,
    fecha_modificacion TIMESTAMP DEFAULT SYSTIMESTAMP,
    estado VARCHAR2(20) DEFAULT 'Activo' 
        CHECK (estado IN ('Activo', 'Convertido', 'Abandonado')),
    CONSTRAINT fk_carrito_cliente FOREIGN KEY (cliente_id) 
        REFERENCES cliente(cliente_id)
);

CREATE TABLE item_carrito (
    item_id NUMBER PRIMARY KEY,
    carrito_id NUMBER NOT NULL,
    variante_id NUMBER NOT NULL,
    cantidad NUMBER NOT NULL CHECK (cantidad > 0),
    precio_unitario NUMBER(10,2) NOT NULL,
    fecha_agregado TIMESTAMP DEFAULT SYSTIMESTAMP,
    CONSTRAINT fk_item_carrito FOREIGN KEY (carrito_id) 
        REFERENCES carrito(carrito_id) ON DELETE CASCADE,
    CONSTRAINT fk_item_variante FOREIGN KEY (variante_id) 
        REFERENCES producto_variante(variante_id)
);

-- TABLA: Órdenes de compra
CREATE TABLE orden_compra (
    orden_id NUMBER PRIMARY KEY,
    numero_orden VARCHAR2(30) NOT NULL UNIQUE,
    cliente_id NUMBER NOT NULL,
    direccion_envio_id NUMBER NOT NULL,
    direccion_facturacion_id NUMBER,
    fecha_orden TIMESTAMP DEFAULT SYSTIMESTAMP,
    subtotal NUMBER(12,2) NOT NULL,
    descuento NUMBER(12,2) DEFAULT 0,
    impuestos NUMBER(12,2) NOT NULL,
    costo_envio NUMBER(10,2) NOT NULL,
    total NUMBER(12,2) NOT NULL,
    metodo_pago VARCHAR2(50) NOT NULL,
    estado VARCHAR2(30) DEFAULT 'Pendiente' CHECK (estado IN (
        'Pendiente', 'Confirmada', 'Procesando', 'Empacando', 
        'Enviada', 'En Tránsito', 'Entregada', 'Cancelada', 'Devuelta')),
    notas_cliente VARCHAR2(1000),
    CONSTRAINT fk_orden_cliente FOREIGN KEY (cliente_id) 
        REFERENCES cliente(cliente_id),
    CONSTRAINT fk_orden_dir_env FOREIGN KEY (direccion_envio_id) 
        REFERENCES direccion_cliente(direccion_id),
    CONSTRAINT fk_orden_dir_fact FOREIGN KEY (direccion_facturacion_id) 
        REFERENCES direccion_cliente(direccion_id)
);

-- TABLA: Detalle de orden (líneas de la orden)
CREATE TABLE detalle_orden (
    detalle_id NUMBER PRIMARY KEY,
    orden_id NUMBER NOT NULL,
    linea_numero NUMBER NOT NULL,
    variante_id NUMBER NOT NULL,
    cantidad NUMBER NOT NULL CHECK (cantidad > 0),
    precio_unitario NUMBER(10,2) NOT NULL,
    descuento_unitario NUMBER(10,2) DEFAULT 0,
    subtotal NUMBER(10,2) NOT NULL,
    almacen_id NUMBER, -- De dónde se despachó
    estado VARCHAR2(30) DEFAULT 'Pendiente' CHECK (estado IN (
        'Pendiente', 'Reservado', 'Empacado', 'Enviado', 'Entregado', 'Devuelto')),
    CONSTRAINT fk_det_orden FOREIGN KEY (orden_id) 
        REFERENCES orden_compra(orden_id) ON DELETE CASCADE,
    CONSTRAINT fk_det_variante FOREIGN KEY (variante_id) 
        REFERENCES producto_variante(variante_id),
    CONSTRAINT fk_det_almacen FOREIGN KEY (almacen_id) 
        REFERENCES almacen(almacen_id),
    CONSTRAINT uk_orden_linea UNIQUE (orden_id, linea_numero)
);

-- TABLA: Paquetes de envío (una orden puede tener múltiples paquetes)
CREATE TABLE paquete_envio (
    paquete_id NUMBER PRIMARY KEY,
    orden_id NUMBER NOT NULL,
    numero_paquete NUMBER NOT NULL,
    numero_guia VARCHAR2(50) UNIQUE,
    transportista VARCHAR2(100),
    peso_kg NUMBER(8,3),
    dimensiones VARCHAR2(50),
    fecha_envio DATE,
    fecha_entrega_estimada DATE,
    fecha_entrega_real DATE,
    estado VARCHAR2(30) DEFAULT 'Preparando' CHECK (estado IN (
        'Preparando', 'Listo para Envío', 'En Tránsito', 
        'En Reparto', 'Entregado', 'Retenido', 'Devuelto')),
    CONSTRAINT fk_paq_orden FOREIGN KEY (orden_id) 
        REFERENCES orden_compra(orden_id),
    CONSTRAINT uk_orden_paquete UNIQUE (orden_id, numero_paquete)
);

-- RELACIÓN N:M: Detalle orden - Paquete (items distribuidos en paquetes)
CREATE TABLE detalle_paquete (
    paquete_id NUMBER,
    detalle_id NUMBER,
    cantidad NUMBER NOT NULL CHECK (cantidad > 0),
    PRIMARY KEY (paquete_id, detalle_id),
    CONSTRAINT fk_dp_paquete FOREIGN KEY (paquete_id) 
        REFERENCES