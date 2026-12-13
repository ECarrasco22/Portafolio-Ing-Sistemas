
/* =========================================================
   BASE DE DATOS: TALLER DE VEHICULOS
   MOTOR: MICROSOFT SQL SERVER
   ========================================================= */

CREATE DATABASE TallerVehiculos;
GO

USE TallerVehiculos;
GO

/* =========================================================
   1. TABLAS DE CATALOGOS Y ENTIDADES PRINCIPALES
   ========================================================= */

-- MARCA
CREATE TABLE MARCA (
    codMarca INT IDENTITY(1,1) PRIMARY KEY,
    nombreMarca NVARCHAR(100) NOT NULL UNIQUE,
    totalVehiculosMarca INT NOT NULL DEFAULT 0,

    CONSTRAINT CK_MARCA_TOTAL
        CHECK (totalVehiculosMarca >= 0)
);
GO

-- CLIENTE
CREATE TABLE CLIENTE (
    codCliente INT IDENTITY(1,1) PRIMARY KEY,
    cedula VARCHAR(20) NOT NULL UNIQUE,
    nombreCliente NVARCHAR(100) NOT NULL,
    apellidoCliente NVARCHAR(100) NOT NULL,
    telefonoCliente VARCHAR(20) NOT NULL,
    totalVehiculos INT NOT NULL DEFAULT 0,

    CONSTRAINT CK_CLIENTE_TOTAL
        CHECK (totalVehiculos >= 0)
);
GO

-- ESTADO DE ORDEN
CREATE TABLE ESTADO (
    codEstado INT IDENTITY(1,1) PRIMARY KEY,
    nombreEstado NVARCHAR(50) NOT NULL UNIQUE
);
GO

-- TIPO DE ORDEN
CREATE TABLE TIPO_DE_ORDEN (
    codTipoOrden INT IDENTITY(1,1) PRIMARY KEY,
    nombreTipoOrden NVARCHAR(100) NOT NULL UNIQUE
);
GO

-- ESPECIALIDAD
CREATE TABLE ESPECIALIDAD (
    codEspecialidad INT IDENTITY(1,1) PRIMARY KEY,
    nombreEspecialidad NVARCHAR(100) NOT NULL UNIQUE
);
GO

-- METODO DE PAGO
CREATE TABLE METODO_DE_PAGO (
    codMetodoPago INT IDENTITY(1,1) PRIMARY KEY,
    nombreMetodoPago NVARCHAR(80) NOT NULL UNIQUE
);
GO

-- ESTADO DE PAGO
CREATE TABLE ESTADO_PAGO (
    codEstadoPago INT IDENTITY(1,1) PRIMARY KEY,
    nombreEstadoPago NVARCHAR(50) NOT NULL UNIQUE
);
GO

-- FALLA
CREATE TABLE FALLA (
    numFalla INT IDENTITY(1,1) PRIMARY KEY,
    nombreFalla NVARCHAR(200) NOT NULL
);
GO

-- SUPLIDOR
CREATE TABLE SUPLIDOR (
    codSuplidor INT IDENTITY(1,1) PRIMARY KEY,
    RNC VARCHAR(20) NOT NULL UNIQUE,
    nombreSuplidor NVARCHAR(150) NOT NULL
);
GO

/* =========================================================
   2. MODELO Y VEHICULO
   ========================================================= */

-- MODELO
CREATE TABLE MODELO (
    codModelo INT IDENTITY(1,1) PRIMARY KEY,
    codMarca INT NOT NULL,
    nombreModelo NVARCHAR(100) NOT NULL,
    totalVehiculosModelo INT NOT NULL DEFAULT 0,

    CONSTRAINT FK_MODELO_MARCA
        FOREIGN KEY (codMarca)
        REFERENCES MARCA(codMarca),

    CONSTRAINT UQ_MODELO_MARCA
        UNIQUE (codModelo, codMarca),

    CONSTRAINT CK_MODELO_TOTAL
        CHECK (totalVehiculosModelo >= 0)
);
GO

-- VEHICULO
CREATE TABLE VEHICULO (
    codVehiculo INT IDENTITY(1,1) PRIMARY KEY,
    codCliente INT NOT NULL,
    codModelo INT NOT NULL,
    codMarca INT NOT NULL,
    placa VARCHAR(15) NOT NULL UNIQUE,
    [year] SMALLINT NOT NULL,
    totalOrdenes INT NOT NULL DEFAULT 0,
    totalFallas INT NOT NULL DEFAULT 0,

    CONSTRAINT FK_VEHICULO_CLIENTE
        FOREIGN KEY (codCliente)
        REFERENCES CLIENTE(codCliente),

    CONSTRAINT FK_VEHICULO_MODELO_MARCA
        FOREIGN KEY (codModelo, codMarca)
        REFERENCES MODELO(codModelo, codMarca),

    CONSTRAINT UQ_VEHICULO_RELACION
        UNIQUE (codVehiculo, codCliente, codModelo, codMarca),

    CONSTRAINT CK_VEHICULO_YEAR
        CHECK ([year] BETWEEN 1900 AND 2100),

    CONSTRAINT CK_VEHICULO_ORDENES
        CHECK (totalOrdenes >= 0),

    CONSTRAINT CK_VEHICULO_FALLAS
        CHECK (totalFallas >= 0)
);
GO

/* =========================================================
   3. MECANICOS
   ========================================================= */

CREATE TABLE MECANICO (
    codMecanico INT IDENTITY(1,1) PRIMARY KEY,
    codEspecialidad INT NOT NULL,
    nombreMecanico NVARCHAR(100) NOT NULL,
    apellidoMecanico NVARCHAR(100) NOT NULL,
    tarifaPorHora DECIMAL(12,2) NOT NULL,
    totalHorasTrabajadas DECIMAL(12,2) NOT NULL DEFAULT 0,

    CONSTRAINT FK_MECANICO_ESPECIALIDAD
        FOREIGN KEY (codEspecialidad)
        REFERENCES ESPECIALIDAD(codEspecialidad),

    CONSTRAINT CK_MECANICO_TARIFA
        CHECK (tarifaPorHora >= 0),

    CONSTRAINT CK_MECANICO_HORAS
        CHECK (totalHorasTrabajadas >= 0)
);
GO

/* =========================================================
   4. ORDENES DE TRABAJO
   ========================================================= */

CREATE TABLE ORDEN (
    numOrden INT IDENTITY(1,1) PRIMARY KEY,
    codVehiculo INT NOT NULL,
    codEstado INT NOT NULL,
    codCliente INT NOT NULL,
    codModelo INT NOT NULL,
    codMarca INT NOT NULL,
    codTipoOrden INT NOT NULL,
    kilometrajeRecibido INT NOT NULL,
    fallaReportada NVARCHAR(500) NOT NULL,
    fechaIngreso DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    fechaEntrega DATETIME2 NULL,

    CONSTRAINT FK_ORDEN_VEHICULO
        FOREIGN KEY (codVehiculo, codCliente, codModelo, codMarca)
        REFERENCES VEHICULO(codVehiculo, codCliente, codModelo, codMarca),

    CONSTRAINT FK_ORDEN_ESTADO
        FOREIGN KEY (codEstado)
        REFERENCES ESTADO(codEstado),

    CONSTRAINT FK_ORDEN_TIPO
        FOREIGN KEY (codTipoOrden)
        REFERENCES TIPO_DE_ORDEN(codTipoOrden),

    CONSTRAINT UQ_ORDEN_VEHICULO
        UNIQUE (numOrden, codVehiculo),

    CONSTRAINT CK_ORDEN_KILOMETRAJE
        CHECK (kilometrajeRecibido >= 0),

    CONSTRAINT CK_ORDEN_FECHAS
        CHECK (fechaEntrega IS NULL OR fechaEntrega >= fechaIngreso)
);
GO

/* =========================================================
   5. REPUESTOS
   ========================================================= */

CREATE TABLE REPUESTO (
    codRepuesto INT IDENTITY(1,1) PRIMARY KEY,
    nombreRepuesto NVARCHAR(150) NOT NULL,
    precioRepuesto DECIMAL(12,2) NOT NULL,
    existencia INT NOT NULL DEFAULT 0,

    CONSTRAINT CK_REPUESTO_PRECIO
        CHECK (precioRepuesto >= 0),

    CONSTRAINT CK_REPUESTO_EXISTENCIA
        CHECK (existencia >= 0)
);
GO

/* =========================================================
   6. REPUESTOS UTILIZADOS EN ORDENES
   ========================================================= */

CREATE TABLE REPUESTOS_ORDEN (
    numOrden INT NOT NULL,
    codRepuesto INT NOT NULL,
    cantidadRepuesto INT NOT NULL,
    precioRepuesto DECIMAL(12,2) NOT NULL,
    importeDeRepuesto DECIMAL(12,2) NOT NULL,

    CONSTRAINT PK_REPUESTOS_ORDEN
        PRIMARY KEY (numOrden, codRepuesto),

    CONSTRAINT FK_REPUESTOS_ORDEN_ORDEN
        FOREIGN KEY (numOrden)
        REFERENCES ORDEN(numOrden),

    CONSTRAINT FK_REPUESTOS_ORDEN_REPUESTO
        FOREIGN KEY (codRepuesto)
        REFERENCES REPUESTO(codRepuesto),

    CONSTRAINT CK_REPUESTOS_CANTIDAD
        CHECK (cantidadRepuesto > 0),

    CONSTRAINT CK_REPUESTOS_PRECIO
        CHECK (precioRepuesto >= 0),

    CONSTRAINT CK_REPUESTOS_IMPORTE
        CHECK (importeDeRepuesto >= 0)
);
GO

/* =========================================================
   7. COMPRA DE REPUESTOS A SUPLIDORES
   ========================================================= */

CREATE TABLE COMPRA_REPUESTO (
    codRepuesto INT NOT NULL,
    codSuplidor INT NOT NULL,
    precioCompra DECIMAL(12,2) NOT NULL,

    CONSTRAINT PK_COMPRA_REPUESTO
        PRIMARY KEY (codRepuesto, codSuplidor),

    CONSTRAINT FK_COMPRA_REPUESTO_REPUESTO
        FOREIGN KEY (codRepuesto)
        REFERENCES REPUESTO(codRepuesto),

    CONSTRAINT FK_COMPRA_REPUESTO_SUPLIDOR
        FOREIGN KEY (codSuplidor)
        REFERENCES SUPLIDOR(codSuplidor),

    CONSTRAINT CK_COMPRA_PRECIO
        CHECK (precioCompra >= 0)
);
GO

/* =========================================================
   8. TRABAJO REALIZADO POR MECANICOS
   ========================================================= */

CREATE TABLE TRABAJO_ORDEN (
    numOrden INT NOT NULL,
    codMecanico INT NOT NULL,
    numFalla INT NOT NULL,
    codEspecialidad INT NOT NULL,
    horasTrabajadas DECIMAL(10,2) NOT NULL,
    tarifaPorHora DECIMAL(12,2) NOT NULL,
    importeManoDeObra DECIMAL(12,2) NOT NULL,

    CONSTRAINT PK_TRABAJO_ORDEN
        PRIMARY KEY (numOrden, codMecanico),

    CONSTRAINT FK_TRABAJO_ORDEN_ORDEN
        FOREIGN KEY (numOrden)
        REFERENCES ORDEN(numOrden),

    CONSTRAINT FK_TRABAJO_ORDEN_MECANICO
        FOREIGN KEY (codMecanico)
        REFERENCES MECANICO(codMecanico),

    CONSTRAINT FK_TRABAJO_ORDEN_FALLA
        FOREIGN KEY (numFalla)
        REFERENCES FALLA(numFalla),

    CONSTRAINT FK_TRABAJO_ORDEN_ESPECIALIDAD
        FOREIGN KEY (codEspecialidad)
        REFERENCES ESPECIALIDAD(codEspecialidad),

    CONSTRAINT CK_TRABAJO_HORAS
        CHECK (horasTrabajadas > 0),

    CONSTRAINT CK_TRABAJO_TARIFA
        CHECK (tarifaPorHora >= 0),

    CONSTRAINT CK_TRABAJO_IMPORTE
        CHECK (importeManoDeObra >= 0)
);
GO

/* =========================================================
   9. RELACION ORDEN - FALLA
   ========================================================= */

CREATE TABLE ORDEN_FALLA (
    numOrden INT NOT NULL,
    numFalla INT NOT NULL,
    codVehiculo INT NOT NULL,
    codMecanico INT NOT NULL,

    CONSTRAINT PK_ORDEN_FALLA
        PRIMARY KEY (numOrden, numFalla),

    CONSTRAINT FK_ORDEN_FALLA_TRABAJO
        FOREIGN KEY (numOrden, codMecanico)
        REFERENCES TRABAJO_ORDEN(numOrden, codMecanico),

    CONSTRAINT FK_ORDEN_FALLA_FALLA
        FOREIGN KEY (numFalla)
        REFERENCES FALLA(numFalla),

    CONSTRAINT FK_ORDEN_FALLA_VEHICULO
        FOREIGN KEY (numOrden, codVehiculo)
        REFERENCES ORDEN(numOrden, codVehiculo)
);
GO

/* =========================================================
   10. FACTURACION
   ========================================================= */

CREATE TABLE FACTURA (
    numFactura INT IDENTITY(1,1) PRIMARY KEY,
    numOrden INT NOT NULL,
    codMetodoPago INT NOT NULL,
    codEstadoPago INT NOT NULL,
    fechaPago DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    subtotal DECIMAL(12,2) NOT NULL,
    ITBIS DECIMAL(12,2) NOT NULL DEFAULT 0,
    montoTotal DECIMAL(12,2) NOT NULL,

    CONSTRAINT FK_FACTURA_ORDEN
        FOREIGN KEY (numOrden)
        REFERENCES ORDEN(numOrden),

    CONSTRAINT FK_FACTURA_METODO_PAGO
        FOREIGN KEY (codMetodoPago)
        REFERENCES METODO_DE_PAGO(codMetodoPago),

    CONSTRAINT FK_FACTURA_ESTADO_PAGO
        FOREIGN KEY (codEstadoPago)
        REFERENCES ESTADO_PAGO(codEstadoPago),

    CONSTRAINT UQ_FACTURA_ORDEN
        UNIQUE (numOrden),

    CONSTRAINT CK_FACTURA_SUBTOTAL
        CHECK (subtotal >= 0),

    CONSTRAINT CK_FACTURA_ITBIS
        CHECK (ITBIS >= 0),

    CONSTRAINT CK_FACTURA_TOTAL
        CHECK (montoTotal >= 0),

    CONSTRAINT CK_FACTURA_CALCULO
        CHECK (montoTotal = subtotal + ITBIS)
);
GO

/* =========================================================
   FIN DE LA CREACION DE LA BASE DE DATOS
   ========================================================= */

   
-- Garantizar que la falla corresponda al trabajo
ALTER TABLE TRABAJO_ORDEN
ADD CONSTRAINT UQ_TRABAJO_ORDEN_FALLA
UNIQUE (numOrden, codMecanico, numFalla);
GO

ALTER TABLE ORDEN_FALLA
DROP CONSTRAINT FK_ORDEN_FALLA_TRABAJO;
GO

ALTER TABLE ORDEN_FALLA
ADD CONSTRAINT FK_ORDEN_FALLA_TRABAJO
FOREIGN KEY (numOrden, codMecanico, numFalla)
REFERENCES TRABAJO_ORDEN(numOrden, codMecanico, numFalla);
GO
