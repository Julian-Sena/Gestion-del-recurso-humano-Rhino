CREATE DATABASE AnkorDB;
USE AnkorDB;

-- ========================================================
-- 1. TABLAS BASE / CATÁLOGOS
-- ========================================================

CREATE TABLE sede (
    id_sede INT NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    presupuesto DECIMAL(15, 2) NOT NULL,
    PRIMARY KEY (id_sede)
);

CREATE TABLE rol (
    id_rol INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(150),
    PRIMARY KEY (id_rol)
);

CREATE TABLE tipo_de_documento (
    id_tipo_documento INT NOT NULL,
    sigla VARCHAR(5) NOT NULL,
    descripcion VARCHAR(50) NOT NULL,
    PRIMARY KEY (id_tipo_documento)
);

CREATE TABLE estado_empleado (
    id_estado_empleado INT NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    descripcion VARCHAR(150),
    PRIMARY KEY (id_estado_empleado)
);

CREATE TABLE cargo (
    id_cargo INT NOT NULL,
    descripcion VARCHAR(100) NOT NULL,
    PRIMARY KEY (id_cargo)
);

CREATE TABLE estado_postulante (
    id_estado_postulante INT NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    descripcion VARCHAR(150),
    PRIMARY KEY (id_estado_postulante)
);

CREATE TABLE estado_solicitud (
    id_estado_solicitud INT NOT NULL,
    estado VARCHAR(50) NOT NULL,
    descripcion VARCHAR(150),
    PRIMARY KEY (id_estado_solicitud)
);

CREATE TABLE tipologia (
    id_tipologia INT NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    descripcion VARCHAR(100),
    estado VARCHAR(20) DEFAULT 'Activo',
    PRIMARY KEY (id_tipologia)
);

CREATE TABLE conceptos_nomina (
    id_concepto INT AUTO_INCREMENT NOT NULL,
    nombre_concepto VARCHAR(100) NOT NULL,
    tipo_concepto VARCHAR(100) NOT NULL,
    PRIMARY KEY (id_concepto)
);

-- ========================================================
-- 2. EMPLEADO Y TABLAS RELACIONADAS
-- ========================================================

CREATE TABLE empleado (
    numero_documento VARCHAR(20) NOT NULL,
    id_tipo_documento INT NOT NULL,
    primer_nombre VARCHAR(100) NOT NULL,
    segundo_nombre VARCHAR(100),
    primer_apellido VARCHAR(100) NOT NULL,
    segundo_apellido VARCHAR(100),
    direccion VARCHAR(100) NOT NULL,
    ciudad VARCHAR(100) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    correo VARCHAR(80) NOT NULL,
    contrasena VARCHAR(255) NOT NULL,
    salario DECIMAL(11, 2) NOT NULL,
    id_rol INT NOT NULL,
    id_sede INT NOT NULL,
    id_cargo INT NOT NULL,
    id_estado_empleado INT NOT NULL,
    PRIMARY KEY (numero_documento),
    UNIQUE (correo),
    FOREIGN KEY (id_tipo_documento) REFERENCES tipo_de_documento(id_tipo_documento),
    FOREIGN KEY (id_rol) REFERENCES rol(id_rol),
    FOREIGN KEY (id_sede) REFERENCES sede(id_sede),
    FOREIGN KEY (id_cargo) REFERENCES cargo(id_cargo),
    FOREIGN KEY (id_estado_empleado) REFERENCES estado_empleado(id_estado_empleado)
);

CREATE TABLE salario (
    id_salario INT NOT NULL,
    empleado_documento VARCHAR(20) NOT NULL,
    salario DECIMAL(11, 2) NOT NULL,
    PRIMARY KEY (id_salario),
    FOREIGN KEY (empleado_documento) REFERENCES empleado(numero_documento)
);

CREATE TABLE telefonos_empleado (
    id_telefono INT AUTO_INCREMENT NOT NULL,
    empleado_documento VARCHAR(20) NOT NULL,
    numero_telefono VARCHAR(20) NOT NULL,
    PRIMARY KEY (id_telefono),
    FOREIGN KEY (empleado_documento) REFERENCES empleado(numero_documento)
);

CREATE TABLE estudios_empleado (
    id_estudio INT AUTO_INCREMENT NOT NULL,
    empleado_documento VARCHAR(20) NOT NULL,
    titulo_estudio VARCHAR(100) NOT NULL,
    PRIMARY KEY (id_estudio),
    FOREIGN KEY (empleado_documento) REFERENCES empleado(numero_documento)
);

CREATE TABLE nomina (
    id_registro_nomina INT AUTO_INCREMENT NOT NULL,
    empleado_documento VARCHAR(20) NOT NULL,
    id_concepto INT NOT NULL,
    valor_novedad DECIMAL(12, 2) NOT NULL,
    PRIMARY KEY (id_registro_nomina),
    FOREIGN KEY (empleado_documento) REFERENCES empleado(numero_documento),
    FOREIGN KEY (id_concepto) REFERENCES conceptos_nomina(id_concepto)
);

CREATE TABLE publicaciones (
    id_publicacion INT AUTO_INCREMENT NOT NULL,
    empleado_documento VARCHAR(20) NOT NULL,
    titulo VARCHAR(100) NOT NULL,
    contenido VARCHAR(255) NOT NULL,
    PRIMARY KEY (id_publicacion),
    FOREIGN KEY (empleado_documento) REFERENCES empleado(numero_documento)
);

CREATE TABLE usuario_ankor (
    id_usuario INT AUTO_INCREMENT NOT NULL,
    id_tipo_documento INT NOT NULL,
    documento VARCHAR(20) NOT NULL,
    primer_nombre VARCHAR(100) NOT NULL,
    segundo_nombre VARCHAR(100),
    primer_apellido VARCHAR(100) NOT NULL,
    segundo_apellido VARCHAR(100),
    direccion VARCHAR(100) NOT NULL,
    ciudad VARCHAR(100) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    correo VARCHAR(80) NOT NULL,
    contrasena VARCHAR(255) NOT NULL,
    PRIMARY KEY (id_usuario),
    UNIQUE (correo),
    FOREIGN KEY (id_tipo_documento) REFERENCES tipo_de_documento(id_tipo_documento)
);

-- ========================================================
-- 3. RECLUTAMIENTO Y SELECCIÓN
-- ========================================================

CREATE TABLE postulante (
    documento_postulante VARCHAR(20) NOT NULL,
    id_tipo_documento INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    informacion VARCHAR(255),
    PRIMARY KEY (documento_postulante),
    FOREIGN KEY (id_tipo_documento) REFERENCES tipo_de_documento(id_tipo_documento)
);

CREATE TABLE oferta_digital (
    id_oferta VARCHAR(10) NOT NULL,
    titulo_cargo VARCHAR(100) NOT NULL,
    descripcion VARCHAR(500),
    salario DECIMAL(11, 2) NOT NULL,
    duracion VARCHAR(100),
    id_sede INT NOT NULL,
    PRIMARY KEY (id_oferta),
    FOREIGN KEY (id_sede) REFERENCES sede(id_sede)
);

CREATE TABLE postulacion (
    id_oferta VARCHAR(10) NOT NULL,
    documento_postulante VARCHAR(20) NOT NULL,
    id_estado_postulante INT NOT NULL,
    PRIMARY KEY (id_oferta, documento_postulante),
    FOREIGN KEY (id_oferta) REFERENCES oferta_digital(id_oferta),
    FOREIGN KEY (documento_postulante) REFERENCES postulante(documento_postulante),
    FOREIGN KEY (id_estado_postulante) REFERENCES estado_postulante(id_estado_postulante)
);

-- ========================================================
-- 4. GESTIÓN DE EMPLEADOS (TURNOS, INCIDENCIAS, SOLICITUDES)
-- ========================================================

CREATE TABLE turno (
    id_turno VARCHAR(10) NOT NULL,
    fecha DATE NOT NULL,
    hora_entrada DATETIME NOT NULL,
    hora_salida DATETIME NOT NULL,
    punto_servicio VARCHAR(50),
    empleado_documento VARCHAR(20) NOT NULL,
    PRIMARY KEY (id_turno),
    FOREIGN KEY (empleado_documento) REFERENCES empleado(numero_documento)
);

CREATE TABLE incidencia (
    codigo_sancion VARCHAR(10) NOT NULL,
    descripcion VARCHAR(300),
    gravedad INT NOT NULL,
    fecha DATETIME NOT NULL,
    empleado_documento VARCHAR(20) NOT NULL,
    PRIMARY KEY (codigo_sancion),
    CONSTRAINT chk_gravedad CHECK (gravedad BETWEEN 1 AND 3),
    FOREIGN KEY (empleado_documento) REFERENCES empleado(numero_documento)
);

-- Relación 1:N corregida: Una solicitud tiene una única tipología
CREATE TABLE solicitud (
    codigo_radicado VARCHAR(10) NOT NULL,
    justificacion VARCHAR(500),
    fecha_radicacion DATETIME NOT NULL,
    soporte_digital VARCHAR(100),
    empleado_documento VARCHAR(20) NOT NULL,
    id_estado_solicitud INT NOT NULL,
    id_tipologia INT NOT NULL,
    PRIMARY KEY (codigo_radicado),
    FOREIGN KEY (empleado_documento) REFERENCES empleado(numero_documento),
    FOREIGN KEY (id_estado_solicitud) REFERENCES estado_solicitud(id_estado_solicitud),
    FOREIGN KEY (id_tipologia) REFERENCES tipologia(id_tipologia)
);

-- ========================================================
-- 5. EVALUACIÓN DE DESEMPEÑO
-- ========================================================

CREATE TABLE evaluacion_desempeno (
    id_evaluacion VARCHAR(10) NOT NULL,
    comentarios VARCHAR(255),
    fecha DATE NOT NULL,
    puntaje_final_ponderado DECIMAL(4, 2),
    empleado_documento VARCHAR(20) NOT NULL,
    PRIMARY KEY (id_evaluacion),
    FOREIGN KEY (empleado_documento) REFERENCES empleado(numero_documento)
);

CREATE TABLE criterio_evaluacion (
    id_criterio VARCHAR(10) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(1000),
    peso_porcentual DECIMAL(5, 2) NOT NULL,
    calificacion DECIMAL(3, 2),
    id_evaluacion VARCHAR(10) NOT NULL,
    PRIMARY KEY (id_criterio),
    FOREIGN KEY (id_evaluacion) REFERENCES evaluacion_desempeno(id_evaluacion)
);

-- ========================================================
-- 6. INSERCIÓN DE DATOS (DML)
-- ========================================================

INSERT INTO sede (id_sede, nombre, presupuesto) VALUES
(1, 'Sede Mosquera', 150000000.00),
(2, 'Sede Funza', 120000000.00);

INSERT INTO rol (id_rol, nombre, descripcion) VALUES
(1, 'Administrador', 'Acceso total al sistema'),
(2, 'Supervisor', 'Gestion de personal, horarios, solicitudes y evaluaciones'),
(3, 'Analista', 'Gestion de documentos, solicitudes de empleo y postulaciones'),
(4, 'Empleado', 'Acceso basico al portal');

INSERT INTO tipo_de_documento (id_tipo_documento, sigla, descripcion) VALUES
(1, 'CC', 'Cedula de Ciudadania'),
(2, 'CE', 'Cedula de Extranjeria'),
(3, 'NIT', 'Numero de Identificacion Tributaria');

INSERT INTO estado_empleado (id_estado_empleado, nombre, descripcion) VALUES
(1, 'Activo', 'Empleado laborando actualmente'),
(2, 'Inactivo', 'Contrato finalizado'),
(3, 'Suspendido', 'Suspension temporal');

INSERT INTO cargo (id_cargo, descripcion) VALUES
(1, 'Desarrollador de Software'),
(2, 'Analista de Recursos Humanos'),
(3, 'Gerente de Operaciones');

INSERT INTO estado_postulante (id_estado_postulante, nombre, descripcion) VALUES
(1, 'En proceso', 'Postulante evaluandose'),
(2, 'Contratado', 'Aceptado en la empresa'),
(3, 'Rechazado', 'No continuo en el proceso');

INSERT INTO estado_solicitud (id_estado_solicitud, estado, descripcion) VALUES
(1, 'Pendiente', 'Solicitud en revision por jefe directo'),
(2, 'Aprobada', 'Solicitud aceptada'),
(3, 'Rechazada', 'Solicitud denegada');

INSERT INTO tipologia (id_tipologia, nombre, descripcion, estado) VALUES
(1, 'Permiso Laboral', 'Permiso por horas o dia', 'Activo'),
(2, 'Incapacidad Medica', 'Incapacidad por EPS', 'Activo'),
(3, 'Vacaciones', 'Solicitud de descanso anual', 'Activo');

INSERT INTO conceptos_nomina (nombre_concepto, tipo_concepto) VALUES
('Salario base', 'Devengo'),
('Bonificacion por desempeno', 'Devengo'),
('Aporte a salud', 'Deduccion'),
('Aporte a pension', 'Deduccion');

INSERT INTO empleado (numero_documento, id_tipo_documento, primer_nombre, segundo_nombre, primer_apellido, segundo_apellido,
                     direccion, ciudad, fecha_nacimiento, correo, contrasena, salario,
                     id_rol, id_sede, id_cargo, id_estado_empleado) VALUES
                     
('1020304050', 1, 'Carlos', NULL, 'Perez', 'Gomez', 'Calle 10 # 5-20', 'Mosquera', '1990-03-15',
 'carlos.perez@ankor.com', 'pass123', 2500000.00, 1, 1, 1, 1),
 
('1098765432', 1, 'Ana', 'Maria', 'Rodriguez', NULL, 'Carrera 7 # 12-45', 'Funza', '1993-08-22',
 'ana.rodriguez@ankor.com', 'pass456', 2200000.00, 2, 1, 2, 1);

INSERT INTO salario (id_salario, empleado_documento, salario) VALUES
(1, '1020304050', 2500000.00),
(2, '1098765432', 2200000.00);

INSERT INTO telefonos_empleado (empleado_documento, numero_telefono) VALUES
('1020304050', '3001234567'),
('1020304050', '3109876543'),
('1098765432', '3201112233');

INSERT INTO estudios_empleado (empleado_documento, titulo_estudio) VALUES
('1020304050', 'Ingeniero de Sistemas'),
('1098765432', 'Psicologa con especializacion en Gestion Humana');

INSERT INTO nomina (empleado_documento, id_concepto, valor_novedad) VALUES
('1020304050', 1, 2500000.00),
('1020304050', 3, -100000.00),
('1098765432', 1, 2200000.00),
('1098765432', 2, 150000.00);

INSERT INTO publicaciones (empleado_documento, titulo, contenido) VALUES
('1098765432', 'Bienvenida', 'Bienvenidos al nuevo portal de talento humano de Ankor');

INSERT INTO usuario_ankor (id_tipo_documento, documento, primer_nombre, segundo_nombre, primer_apellido, segundo_apellido,
                           direccion, ciudad, fecha_nacimiento, correo, contrasena) VALUES
(1, '1122334455', 'Laura', NULL, 'Gutierrez', 'Mora', 'Calle 50 # 20-10', 'Bogota', '1998-11-02',
 'laura.gutierrez@correo.com', 'pass789');

INSERT INTO postulante (documento_postulante, id_tipo_documento, nombre, informacion) VALUES
('9876543210', 1, 'Luis Fernando Torres', 'Ingeniero de Sistemas con 3 años de experiencia'),
('1928374650', 1, 'Sofia Martinez', 'Especialista en seleccion de talento humano'),
('5647382910', 1, 'Miguel Angel Castro', 'Tecnologo en contabilidad');

INSERT INTO oferta_digital (id_oferta, titulo_cargo, descripcion, salario, duracion, id_sede) VALUES
('OF01', 'Desarrollador Backend', 'Vacante para programador Node.js/Java', 3000000.00, 'Indefinido', 1),
('OF02', 'Analista de Nomina', 'Encargado de calculo de pagos y beneficios', 1800000.00, '12 meses', 2);

INSERT INTO postulacion (id_oferta, documento_postulante, id_estado_postulante) VALUES
('OF01', '9876543210', 1),
('OF02', '1928374650', 1),
('OF02', '9876543210', 3);

INSERT INTO turno (id_turno, fecha, hora_entrada, hora_salida, punto_servicio, empleado_documento) VALUES
('T001', '2026-06-01', '2026-06-01 08:00:00', '2026-06-01 17:00:00', 'Recepcion Principal', '1020304050'),
('T002', '2026-06-01', '2026-06-01 09:00:00', '2026-06-01 18:00:00', 'Oficina de Talento', '1098765432');

INSERT INTO incidencia (codigo_sancion, descripcion, gravedad, fecha, empleado_documento) VALUES
('INC01', 'Llegada tarde injustificada por mas de 45 minutos', 1, '2026-06-01 08:50:00', '1020304050');

-- Inserción directa de la tipología (id_tipologia = 1) en la solicitud
INSERT INTO solicitud (codigo_radicado, justificacion, fecha_radicacion, soporte_digital, empleado_documento, id_estado_solicitud, id_tipologia) VALUES
('RAD01', 'Cita medica odontologica', '2026-06-02 10:30:00', 'soporte_medico.pdf', '1020304050', 1, 1);

INSERT INTO evaluacion_desempeno (id_evaluacion, comentarios, fecha, puntaje_final_ponderado, empleado_documento) VALUES
('EV01', 'Excelente desempeño general en el trimestre', '2026-05-30', 4.50, '1020304050');

INSERT INTO criterio_evaluacion (id_criterio, nombre, descripcion, peso_porcentual, calificacion, id_evaluacion) VALUES
('CR01', 'Cumplimiento de metas', 'Grado de cumplimiento de los objetivos del trimestre', 50.00, 4.60, 'EV01'),
('CR02', 'Trabajo en equipo', 'Colaboración y comunicación con el equipo', 50.00, 4.40, 'EV01');

-- ========================================================
-- 7. CONSULTAS (Actualizadas)
-- ========================================================

-- 1. Empleados con su sede, cargo y estado
SELECT 
    e.numero_documento,
    CONCAT_WS(' ', e.primer_nombre, e.segundo_nombre, e.primer_apellido, e.segundo_apellido) AS nombre_completo,
    e.correo,
    e.salario,
    s.nombre AS sede,
    c.descripcion AS cargo,
    es.nombre AS estado_empleado
FROM empleado e
JOIN sede s ON e.id_sede = s.id_sede
JOIN cargo c ON e.id_cargo = c.id_cargo
JOIN estado_empleado es ON e.id_estado_empleado = es.id_estado_empleado;

-- 2. Promedio salarial por sede
SELECT 
    s.nombre AS sede,
    COUNT(e.numero_documento) AS total_empleados,
    AVG(e.salario) AS salario_promedio
FROM sede s
LEFT JOIN empleado e ON s.id_sede = e.id_sede
GROUP BY s.id_sede, s.nombre;

-- 3. Turnos asignados por empleado
SELECT 
    CONCAT_WS(' ', e.primer_nombre, e.primer_apellido) AS empleado,
    t.id_turno,
    t.fecha,
    t.hora_entrada,
    t.hora_salida,
    t.punto_servicio
FROM turno t
JOIN empleado e ON t.empleado_documento = e.numero_documento;

-- 4. Postulantes, ofertas a las que aplican y estado de cada postulación
SELECT 
    p.nombre AS postulante,
    p.informacion AS perfil,
    od.titulo_cargo AS oferta_empleo,
    od.salario AS salario_ofrecido,
    ep.nombre AS estado_postulacion
FROM postulacion pos
JOIN postulante p ON pos.documento_postulante = p.documento_postulante
JOIN oferta_digital od ON pos.id_oferta = od.id_oferta
JOIN estado_postulante ep ON pos.id_estado_postulante = ep.id_estado_postulante;

-- 5. Solicitudes con tipología y estado (Modificada: JOIN directo)
SELECT 
    CONCAT_WS(' ', e.primer_nombre, e.primer_apellido) AS empleado,
    s.codigo_radicado,
    s.justificacion,
    s.fecha_radicacion,
    t.nombre AS tipo_solicitud,
    es.estado AS estado_solicitud
FROM solicitud s
JOIN empleado e ON s.empleado_documento = e.numero_documento
JOIN estado_solicitud es ON s.id_estado_solicitud = es.id_estado_solicitud
JOIN tipologia t ON s.id_tipologia = t.id_tipologia;

-- 6. Incidencias registradas
SELECT 
    CONCAT_WS(' ', e.primer_nombre, e.primer_apellido) AS empleado,
    i.codigo_sancion,
    i.descripcion AS motivo_incidencia,
    i.gravedad,
    i.fecha
FROM incidencia i
JOIN empleado e ON i.empleado_documento = e.numero_documento;

-- 7. Empleados por tipo de documento
SELECT 
    td.sigla AS tipo_documento,
    td.descripcion,
    COUNT(e.numero_documento) AS total_empleados
FROM tipo_de_documento td
LEFT JOIN empleado e ON e.id_tipo_documento = td.id_tipo_documento
GROUP BY td.id_tipo_documento, td.sigla, td.descripcion;

-- 8. Empleados con salario entre 2.000.000 y 4.000.000
SELECT 
    CONCAT_WS(' ', primer_nombre, primer_apellido) AS empleado,
    salario
FROM empleado
WHERE salario BETWEEN 2000000 AND 4000000
ORDER BY salario DESC;

-- 9. Empleados con correo corporativo
SELECT 
    CONCAT_WS(' ', primer_nombre, primer_apellido) AS empleado,
    correo
FROM empleado
WHERE correo LIKE '%@ankor.com';

-- 10. Salario mínimo, máximo y promedio por cargo
SELECT 
    c.descripcion AS cargo,
    MIN(e.salario) AS salario_minimo,
    MAX(e.salario) AS salario_maximo,
    AVG(e.salario) AS salario_promedio
FROM cargo c
JOIN empleado e ON e.id_cargo = c.id_cargo
GROUP BY c.id_cargo, c.descripcion;

-- 11. Tipologías más solicitadas (Modificada: LEFT JOIN con solicitud)
SELECT 
    t.nombre AS tipologia,
    COUNT(s.codigo_radicado) AS total_solicitudes
FROM tipologia t
LEFT JOIN solicitud s ON s.id_tipologia = t.id_tipologia
GROUP BY t.id_tipologia, t.nombre
ORDER BY total_solicitudes DESC;

-- 12. Postulantes que no han aplicado a ninguna vacante
SELECT 
    p.nombre,
    p.informacion
FROM postulante p
LEFT JOIN postulacion pos ON pos.documento_postulante = p.documento_postulante
WHERE pos.id_oferta IS NULL;

-- 13. Evaluaciones de desempeño con sus criterios
SELECT 
    CONCAT_WS(' ', e.primer_nombre, e.primer_apellido) AS empleado,
    c.descripcion AS cargo,
    ev.id_evaluacion,
    ev.fecha,
    ev.puntaje_final_ponderado,
    cr.nombre AS criterio,
    cr.peso_porcentual,
    cr.calificacion,
    ev.comentarios
FROM evaluacion_desempeno ev
JOIN empleado e ON ev.empleado_documento = e.numero_documento
JOIN cargo c ON e.id_cargo = c.id_cargo
LEFT JOIN criterio_evaluacion cr ON ev.id_evaluacion = cr.id_evaluacion;

-- 14. Total neto de nómina por empleado (devengos menos deducciones)
SELECT 
    CONCAT_WS(' ', e.primer_nombre, e.primer_apellido) AS empleado,
    SUM(n.valor_novedad) AS total_neto
FROM nomina n
JOIN empleado e ON n.empleado_documento = e.numero_documento
GROUP BY e.numero_documento, e.primer_nombre, e.primer_apellido;

-- 15. Empleados con sus teléfonos y estudios
SELECT 
    CONCAT_WS(' ', e.primer_nombre, e.primer_apellido) AS empleado,
    GROUP_CONCAT(DISTINCT t.numero_telefono SEPARATOR ', ') AS telefonos,
    GROUP_CONCAT(DISTINCT es.titulo_estudio SEPARATOR ' | ') AS estudios
FROM empleado e
LEFT JOIN telefonos_empleado t ON t.empleado_documento = e.numero_documento
LEFT JOIN estudios_empleado es ON es.empleado_documento = e.numero_documento
GROUP BY e.numero_documento, e.primer_nombre, e.primer_apellido;

-- Nota: La consulta anterior de "Solicitudes con más de una tipología" (antigua query 16) 
-- se elimina ya que la relación 1:N impide que una solicitud tenga múltiples tipologías.

-- 16. Postulantes que aplicaron a más de una oferta
SELECT 
    p.nombre,
    COUNT(pos.id_oferta) AS total_ofertas
FROM postulante p
JOIN postulacion pos ON pos.documento_postulante = p.documento_postulante
GROUP BY p.documento_postulante, p.nombre
HAVING COUNT(pos.id_oferta) > 1;

-- 17. Empleados con salario mayor al promedio general (subconsulta)
SELECT 
    CONCAT_WS(' ', primer_nombre, primer_apellido) AS empleado,
    salario
FROM empleado
WHERE salario > (SELECT AVG(salario) FROM empleado)
ORDER BY salario DESC;

-- 18. Ranking de evaluaciones de desempeño por sede (requiere MySQL 8+)
SELECT 
    s.nombre AS sede,
    CONCAT_WS(' ', e.primer_nombre, e.primer_apellido) AS empleado,
    ev.puntaje_final_ponderado,
    RANK() OVER (PARTITION BY s.id_sede ORDER BY ev.puntaje_final_ponderado DESC) AS posicion
FROM evaluacion_desempeno ev
JOIN empleado e ON ev.empleado_documento = e.numero_documento
JOIN sede s ON e.id_sede = s.id_sede;

-- 19. Empleados que no tienen ninguna incidencia
SELECT 
    CONCAT_WS(' ', e.primer_nombre, e.primer_apellido) AS empleado
FROM empleado e
WHERE NOT EXISTS (
    SELECT 1 FROM incidencia i WHERE i.empleado_documento = e.numero_documento
);

-- 20. Empleados con más incidencias y su gravedad promedio
SELECT 
    CONCAT_WS(' ', e.primer_nombre, e.primer_apellido) AS empleado,
    COUNT(i.codigo_sancion) AS total_incidencias,
    AVG(i.gravedad) AS gravedad_promedio
FROM empleado e
JOIN incidencia i ON i.empleado_documento = e.numero_documento
GROUP BY e.numero_documento, e.primer_nombre, e.primer_apellido
ORDER BY total_incidencias DESC;

-- 21. Horas trabajadas en cada turno
SELECT 
    CONCAT_WS(' ', e.primer_nombre, e.primer_apellido) AS empleado,
    t.id_turno,
    t.fecha,
    TIMESTAMPDIFF(HOUR, t.hora_entrada, t.hora_salida) AS horas_turno
FROM turno t
JOIN empleado e ON t.empleado_documento = e.numero_documento
ORDER BY t.fecha, e.primer_apellido;

-- 22. Presupuesto de cada sede frente a lo que se paga en salarios
SELECT 
    s.nombre AS sede,
    s.presupuesto,
    COALESCE(SUM(e.salario), 0) AS total_salarios,
    ROUND(COALESCE(SUM(e.salario), 0) / s.presupuesto * 100, 2) AS porcentaje_del_presupuesto
FROM sede s
LEFT JOIN empleado e ON e.id_sede = s.id_sede
GROUP BY s.id_sede, s.nombre, s.presupuesto;

-- 23. Edad de cada empleado
SELECT 
    CONCAT_WS(' ', primer_nombre, primer_apellido) AS empleado,
    fecha_nacimiento,
    TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) AS edad
FROM empleado
ORDER BY edad DESC;

-- 24. Ofertas con el número de postulantes (incluye ofertas sin postulantes)
SELECT 
    od.id_oferta,
    od.titulo_cargo,
    s.nombre AS sede,
    COUNT(pos.documento_postulante) AS total_postulantes
FROM oferta_digital od
JOIN sede s ON od.id_sede = s.id_sede
LEFT JOIN postulacion pos ON pos.id_oferta = od.id_oferta
GROUP BY od.id_oferta, od.titulo_cargo, s.nombre
ORDER BY total_postulantes DESC;

-- 25. Solicitudes pendientes y días transcurridos desde que se radicaron
SELECT 
    s.codigo_radicado,
    CONCAT_WS(' ', e.primer_nombre, e.primer_apellido) AS empleado,
    s.fecha_radicacion,
    DATEDIFF(CURDATE(), s.fecha_radicacion) AS dias_en_espera
FROM solicitud s
JOIN empleado e ON s.empleado_documento = e.numero_documento
JOIN estado_solicitud es ON s.id_estado_solicitud = es.id_estado_solicitud
WHERE es.estado = 'Pendiente'
ORDER BY dias_en_espera DESC;

-- 26. Empleados que aún no tienen evaluación de desempeño
SELECT 
    CONCAT_WS(' ', e.primer_nombre, e.primer_apellido) AS empleado,
    c.descripcion AS cargo
FROM empleado e
JOIN cargo c ON e.id_cargo = c.id_cargo
LEFT JOIN evaluacion_desempeno ev ON ev.empleado_documento = e.numero_documento
WHERE ev.id_evaluacion IS NULL;

-- 27. Resumen por sede: empleados, salario promedio, incidencias y puntaje promedio de evaluación
SELECT 
    s.nombre AS sede,
    (SELECT COUNT(*) FROM empleado e WHERE e.id_sede = s.id_sede) AS total_empleados,
    (SELECT AVG(e.salario) FROM empleado e WHERE e.id_sede = s.id_sede) AS salario_promedio,
    (SELECT COUNT(*) FROM incidencia i 
        JOIN empleado e ON i.empleado_documento = e.numero_documento 
        WHERE e.id_sede = s.id_sede) AS total_incidencias,
    (SELECT AVG(ev.puntaje_final_ponderado) FROM evaluacion_desempeno ev 
        JOIN empleado e ON ev.empleado_documento = e.numero_documento 
        WHERE e.id_sede = s.id_sede) AS puntaje_promedio
FROM sede s;

-- 28. Vista de info personal del empleado con su sede, cargo y estado actual
CREATE VIEW vw_empleado_resumen AS
SELECT 
    e.numero_documento,
    CONCAT_WS(' ', e.primer_nombre, e.segundo_nombre, e.primer_apellido, e.segundo_apellido) AS nombre_completo,
    e.correo,
    e.salario,
    s.nombre AS sede,
    c.descripcion AS cargo,
    es.nombre AS estado_empleado
FROM empleado e
JOIN sede s ON e.id_sede = s.id_sede
JOIN cargo c ON e.id_cargo = c.id_cargo
JOIN estado_empleado es ON e.id_estado_empleado = es.id_estado_empleado;

-- Pa ver la vista
(SELECT * FROM vw_empleado_resumen);

-- 29. Vista para mostrar las solicitudes del empleado con su tipología y estado de la solicitud.
CREATE VIEW vw_solicitudes_detalle AS
SELECT 
    s.codigo_radicado,
    CONCAT_WS(' ', e.primer_nombre, e.primer_apellido) AS empleado,
    t.nombre AS tipologia,
    es.estado AS estado_solicitud,
    s.fecha_radicacion,
    s.justificacion,
    s.soporte_digital
FROM solicitud s
JOIN empleado e ON s.empleado_documento = e.numero_documento
JOIN tipologia t ON s.id_tipologia = t.id_tipologia
JOIN estado_solicitud es ON s.id_estado_solicitud = es.id_estado_solicitud;

-- 30. Consulta a la vista para ver todas las solicitudes que están pendientes (solo hay una auxilio)
SELECT * FROM vw_solicitudes_detalle;

-- 31. Procedimiento almacenado para registrar una nueva solicitud y su fecha (el estado pendiente sería id 1)

DELIMITER //

CREATE PROCEDURE sp_registrar_solicitud (
    IN p_codigo_radicado VARCHAR(10),
    IN p_justificacion VARCHAR(500),
    IN p_soporte_digital VARCHAR(100),
    IN p_empleado_documento VARCHAR(20),
    IN p_id_tipologia INT
)
BEGIN
    INSERT INTO solicitud (
        codigo_radicado, 
        justificacion, 
        fecha_radicacion, 
        soporte_digital, 
        empleado_documento, 
        id_estado_solicitud, 
        id_tipologia
    ) 
    VALUES (
        p_codigo_radicado, 
        p_justificacion, 
        NOW(), 
        p_soporte_digital, 
        p_empleado_documento, 
        1,
        p_id_tipologia
    );
END //

DELIMITER ;

-- 32. Ejemplo de como registrar algo usando el procedimiento almacenado anterior
CALL sp_registrar_solicitud('RAD02', 'Cita médica general', 'incapacidad.pdf', '1020304050', 2);

-- SELECT * FROM solicitud
SELECT * FROM solicitud;