-- ============================================================
--  Base de datos: Ferretería y Materiales Los Jardines
--  Motor: MySQL 8.0 (también corre en MariaDB 10.5+)
--  Generado a partir del Diccionario de Datos
--  Orden: las tablas se crean de padres a hijos (por las FK)
--  Versión 2: incluye los triggers, funciones y procedimientos
--  descritos en el documento del proyecto (sección final)
-- ============================================================

DROP DATABASE IF EXISTS ferreteria_los_jardines;
CREATE DATABASE ferreteria_los_jardines
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ferreteria_los_jardines;

-- Catálogo de provincias.
CREATE TABLE provincia (
  codProvincia TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreProvincia VARCHAR(60) NOT NULL,
  PRIMARY KEY (codProvincia),
  CONSTRAINT uk_provincia_nombre UNIQUE (nombreProvincia)
) ENGINE=InnoDB;

-- Catálogo de municipios asociados a provincias.
CREATE TABLE municipio (
  codMunicipio SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  codProvincia TINYINT UNSIGNED NOT NULL,
  nombreMunicipio VARCHAR(60) NOT NULL,
  PRIMARY KEY (codMunicipio),
  CONSTRAINT fk_municipio_codprovincia FOREIGN KEY (codProvincia) REFERENCES provincia (codProvincia) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT uk_municipio_provincia UNIQUE (codProvincia, nombreMunicipio)
) ENGINE=InnoDB;

-- Catálogo de sectores asociados a municipios (con provincia desnormalizada).
CREATE TABLE sector (
  codSector MEDIUMINT UNSIGNED NOT NULL AUTO_INCREMENT,
  codMunicipio SMALLINT UNSIGNED NOT NULL,
  codProvincia TINYINT UNSIGNED NOT NULL,
  nombreSector VARCHAR(60) NOT NULL,
  PRIMARY KEY (codSector),
  CONSTRAINT fk_sector_codmunicipio FOREIGN KEY (codMunicipio) REFERENCES municipio (codMunicipio) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_sector_codprovincia FOREIGN KEY (codProvincia) REFERENCES provincia (codProvincia) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT uk_sector_municipio UNIQUE (codMunicipio, nombreSector)
) ENGINE=InnoDB;

-- Catálogo de calles asociadas a sectores (con municipio y provincia desnormalizados).
CREATE TABLE calle (
  codCalle MEDIUMINT UNSIGNED NOT NULL AUTO_INCREMENT,
  codSector MEDIUMINT UNSIGNED NOT NULL,
  codMunicipio SMALLINT UNSIGNED NOT NULL,
  codProvincia TINYINT UNSIGNED NOT NULL,
  nombreCalle VARCHAR(80) NOT NULL,
  numeroCalle VARCHAR(10) NULL DEFAULT NULL,
  PRIMARY KEY (codCalle),
  CONSTRAINT fk_calle_codsector FOREIGN KEY (codSector) REFERENCES sector (codSector) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_calle_codmunicipio FOREIGN KEY (codMunicipio) REFERENCES municipio (codMunicipio) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_calle_codprovincia FOREIGN KEY (codProvincia) REFERENCES provincia (codProvincia) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Direcciones físicas con la cadena geográfica completa.
CREATE TABLE direccion (
  codDireccion INT UNSIGNED NOT NULL AUTO_INCREMENT,
  codCalle MEDIUMINT UNSIGNED NULL DEFAULT NULL,
  codSector MEDIUMINT UNSIGNED NULL DEFAULT NULL,
  codMunicipio SMALLINT UNSIGNED NULL DEFAULT NULL,
  codProvincia TINYINT UNSIGNED NULL DEFAULT NULL,
  descripcionDireccion VARCHAR(150) NULL DEFAULT NULL,
  PRIMARY KEY (codDireccion),
  CONSTRAINT fk_direccion_codcalle FOREIGN KEY (codCalle) REFERENCES calle (codCalle) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_direccion_codsector FOREIGN KEY (codSector) REFERENCES sector (codSector) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_direccion_codmunicipio FOREIGN KEY (codMunicipio) REFERENCES municipio (codMunicipio) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_direccion_codprovincia FOREIGN KEY (codProvincia) REFERENCES provincia (codProvincia) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Tipos de documento de identidad (cédula, RNC, pasaporte).
CREATE TABLE tipoDocumento (
  codTipoDocumento TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreTipoDocumento VARCHAR(30) NOT NULL,
  PRIMARY KEY (codTipoDocumento),
  CONSTRAINT uk_tipodocumento_nombre UNIQUE (nombreTipoDocumento)
) ENGINE=InnoDB;

-- Plazos de crédito disponibles, en días.
CREATE TABLE plazo (
  codPlazo TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  diasPlazo SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (codPlazo),
  CONSTRAINT uk_plazo_diasplazo UNIQUE (diasPlazo),
  CONSTRAINT chk_plazo_1 CHECK (diasPlazo > 0)
) ENGINE=InnoDB;

-- Condiciones de pago de una factura (contado o crédito).
CREATE TABLE condicionPago (
  codCondicionPago TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreCondicionPago VARCHAR(30) NOT NULL,
  PRIMARY KEY (codCondicionPago),
  CONSTRAINT uk_condicionpago_nombre UNIQUE (nombreCondicionPago)
) ENGINE=InnoDB;

-- Formas de pago aceptadas y sus totales acumulados.
CREATE TABLE formaDePago (
  codFormaDePago TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreFormaDePago VARCHAR(30) NOT NULL,
  totalCobros DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  totalPago DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  totalPagoFC DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  totalPagoCxP DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (codFormaDePago),
  CONSTRAINT uk_formadepago_nombre UNIQUE (nombreFormaDePago)
) ENGINE=InnoDB;

-- Catálogo de bancos usados en pagos y cobros.
CREATE TABLE banco (
  codBanco TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreBanco VARCHAR(60) NOT NULL,
  telefonoPrincipal VARCHAR(15) NULL DEFAULT NULL,
  PRIMARY KEY (codBanco),
  CONSTRAINT uk_banco_nombre UNIQUE (nombreBanco)
) ENGINE=InnoDB;

-- Estados de una factura de venta (Pendiente, Abonada, Pagada, Anulada).
CREATE TABLE estadoFactura (
  codEstadoFactura TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreEstadoFactura VARCHAR(30) NOT NULL,
  PRIMARY KEY (codEstadoFactura),
  CONSTRAINT uk_estadofactura_nombre UNIQUE (nombreEstadoFactura)
) ENGINE=InnoDB;

-- Estados de una compra o factura de compra a suplidor.
CREATE TABLE EstadoCompra (
  codEstadoCompra TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreEstadoCompra VARCHAR(30) NOT NULL,
  PRIMARY KEY (codEstadoCompra),
  CONSTRAINT uk_estadocompra_nombre UNIQUE (nombreEstadoCompra)
) ENGINE=InnoDB;

-- Estados de un comprobante fiscal (NCF).
CREATE TABLE EstadoNCF (
  codEstadoNCF TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreEstadoNCF VARCHAR(30) NOT NULL,
  PRIMARY KEY (codEstadoNCF),
  CONSTRAINT uk_estadoncf_nombre UNIQUE (nombreEstadoNCF)
) ENGINE=InnoDB;

-- Estados de una cuenta por cobrar.
CREATE TABLE EstadoCxC (
  codEstadoCxC TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nomEstadoCxC VARCHAR(30) NOT NULL,
  PRIMARY KEY (codEstadoCxC),
  CONSTRAINT uk_estadocxc_nombre UNIQUE (nomEstadoCxC)
) ENGINE=InnoDB;

-- Estados de una cuenta por pagar.
CREATE TABLE EstadoCxP (
  codEstadoCxP TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nomEstadoCxP VARCHAR(30) NOT NULL,
  PRIMARY KEY (codEstadoCxP),
  CONSTRAINT uk_estadocxp_nombre UNIQUE (nomEstadoCxP)
) ENGINE=InnoDB;

-- Estados de una nómina (abierta o cerrada).
CREATE TABLE estadoNomina (
  codEstado_nomina TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreEstado_nomina VARCHAR(30) NOT NULL,
  PRIMARY KEY (codEstado_nomina),
  CONSTRAINT uk_estadonomina_nombre UNIQUE (nombreEstado_nomina)
) ENGINE=InnoDB;

-- Tipos de movimiento de inventario. signo = +1 entrada, -1 salida (lo usa el trigger de existencia).
CREATE TABLE tipoMovimiento (
  codTipoMovimiento TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreTipoMovimiento VARCHAR(40) NOT NULL,
  signo TINYINT NOT NULL,
  PRIMARY KEY (codTipoMovimiento),
  CONSTRAINT uk_tipomovimiento_nombre UNIQUE (nombreTipoMovimiento),
  CONSTRAINT chk_tipomovimiento_signo CHECK (signo IN (1,-1))
) ENGINE=InnoDB;

-- Tipos de almacén.
CREATE TABLE tipoAlmacen (
  codTipoAlmacen TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreTipoAlmacen VARCHAR(40) NOT NULL,
  PRIMARY KEY (codTipoAlmacen),
  CONSTRAINT uk_tipoalmacen_nombre UNIQUE (nombreTipoAlmacen)
) ENGINE=InnoDB;

-- Tipos de comprobante fiscal según la DGII (01 Crédito Fiscal, 02 Consumo, etc.).
CREATE TABLE tipoComprobante (
  codTipoComprobante TINYINT UNSIGNED NOT NULL,
  nombreTipoComprobante VARCHAR(60) NOT NULL,
  PRIMARY KEY (codTipoComprobante),
  CONSTRAINT chk_tipocomprobante_2 CHECK (codTipoComprobante BETWEEN 1 AND 99),
  CONSTRAINT uk_tipocomprobante_nombre UNIQUE (nombreTipoComprobante)
) ENGINE=InnoDB;

-- Rangos de secuencias de comprobantes autorizados por la DGII.
CREATE TABLE RangoComprobante (
  codRangoComprobante SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  codTipoComprobante TINYINT UNSIGNED NOT NULL,
  letraSerie CHAR(1) NOT NULL DEFAULT 'B',
  inicioSecuencia INT UNSIGNED NOT NULL,
  finSecuencia INT UNSIGNED NOT NULL,
  fechaValidez DATE NULL DEFAULT NULL,
  activo BOOLEAN NOT NULL DEFAULT 1,
  PRIMARY KEY (codRangoComprobante),
  CONSTRAINT fk_rangocomprobante_codtipocomprobante FOREIGN KEY (codTipoComprobante) REFERENCES tipoComprobante (codTipoComprobante) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_rangocomprobante_3 CHECK (letraSerie IN ('B','E')),
  CONSTRAINT chk_rangocomprobante_4 CHECK (inicioSecuencia >= 1),
  CONSTRAINT chk_rangocomprobante_5 CHECK (finSecuencia >= inicioSecuencia)
) ENGINE=InnoDB;

-- Comprobantes fiscales (NCF) generados a partir de cada rango autorizado.
CREATE TABLE ComprobanteFiscal (
  NCF CHAR(11) NOT NULL,
  codRangoComprobante SMALLINT UNSIGNED NOT NULL,
  codEstadoNCF TINYINT UNSIGNED NOT NULL DEFAULT 1,
  secuenciaActual INT UNSIGNED NOT NULL,
  fechaEmision DATE NULL DEFAULT NULL,
  PRIMARY KEY (NCF),
  CONSTRAINT chk_comprobantefiscal_6 CHECK (CHAR_LENGTH(NCF) = 11),
  CONSTRAINT fk_comprobantefiscal_codrangocomprobante FOREIGN KEY (codRangoComprobante) REFERENCES RangoComprobante (codRangoComprobante) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_comprobantefiscal_codestadoncf FOREIGN KEY (codEstadoNCF) REFERENCES EstadoNCF (codEstadoNCF) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Cargos o puestos de la ferretería.
CREATE TABLE cargo (
  codCargo TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreCargo VARCHAR(50) NOT NULL,
  salarioBruto DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (codCargo),
  CONSTRAINT uk_cargo_nombre UNIQUE (nombreCargo),
  CONSTRAINT chk_cargo_7 CHECK (salarioBruto >= 0)
) ENGINE=InnoDB;

-- Sucursales de la ferretería (con dirección y cadena geográfica).
CREATE TABLE sucursal (
  codSucursal TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreSucursal VARCHAR(60) NOT NULL,
  telefonoPrincipal VARCHAR(15) NOT NULL,
  codDireccion INT UNSIGNED NOT NULL,
  codProvincia TINYINT UNSIGNED NOT NULL,
  codMunicipio SMALLINT UNSIGNED NOT NULL,
  codSector MEDIUMINT UNSIGNED NOT NULL,
  codCalle MEDIUMINT UNSIGNED NOT NULL,
  estaActiva BOOLEAN NOT NULL DEFAULT 1,
  PRIMARY KEY (codSucursal),
  CONSTRAINT uk_sucursal_nombre UNIQUE (nombreSucursal),
  CONSTRAINT fk_sucursal_coddireccion FOREIGN KEY (codDireccion) REFERENCES direccion (codDireccion) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_sucursal_codprovincia FOREIGN KEY (codProvincia) REFERENCES provincia (codProvincia) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_sucursal_codmunicipio FOREIGN KEY (codMunicipio) REFERENCES municipio (codMunicipio) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_sucursal_codsector FOREIGN KEY (codSector) REFERENCES sector (codSector) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_sucursal_codcalle FOREIGN KEY (codCalle) REFERENCES calle (codCalle) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Empleados de la ferretería.
CREATE TABLE empleado (
  codEmpleado SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  codTipoDocumento TINYINT UNSIGNED NOT NULL,
  codCargo TINYINT UNSIGNED NOT NULL,
  codSucursal TINYINT UNSIGNED NOT NULL,
  cedula CHAR(11) NOT NULL,
  nombreEmpleado VARCHAR(50) NOT NULL,
  apellidoEmpleado VARCHAR(50) NOT NULL,
  telefonoPrincipal VARCHAR(15) NOT NULL,
  correo_electronico VARCHAR(100) NOT NULL,
  fecha_contratacion DATE NOT NULL,
  estaActivo BOOLEAN NOT NULL DEFAULT 1,
  PRIMARY KEY (codEmpleado),
  CONSTRAINT fk_empleado_codtipodocumento FOREIGN KEY (codTipoDocumento) REFERENCES tipoDocumento (codTipoDocumento) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_empleado_codcargo FOREIGN KEY (codCargo) REFERENCES cargo (codCargo) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_empleado_codsucursal FOREIGN KEY (codSucursal) REFERENCES sucursal (codSucursal) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT uk_empleado_cedula UNIQUE (cedula),
  CONSTRAINT chk_empleado_8 CHECK (cedula REGEXP '^[0-9]{11}$'),
  CONSTRAINT uk_empleado_correo_electronico UNIQUE (correo_electronico)
) ENGINE=InnoDB;

-- Clientes de la ferretería; incluye el registro especial "Consumidor final".
CREATE TABLE cliente (
  codCliente INT UNSIGNED NOT NULL AUTO_INCREMENT,
  codDireccion INT UNSIGNED NULL DEFAULT NULL,
  codProvincia TINYINT UNSIGNED NULL DEFAULT NULL,
  codMunicipio SMALLINT UNSIGNED NULL DEFAULT NULL,
  codSector MEDIUMINT UNSIGNED NULL DEFAULT NULL,
  codCalle MEDIUMINT UNSIGNED NULL DEFAULT NULL,
  codTipoDocumento TINYINT UNSIGNED NULL DEFAULT NULL,
  codPlazo TINYINT UNSIGNED NULL DEFAULT NULL,
  nombreCliente VARCHAR(100) NOT NULL,
  numeroIdentificacion VARCHAR(20) NULL DEFAULT NULL,
  telefonoPrincipal VARCHAR(15) NULL DEFAULT NULL,
  totalCompras DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  balance_cliente DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  credito_cliente DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  estaActivo BOOLEAN NOT NULL DEFAULT 1,
  PRIMARY KEY (codCliente),
  CONSTRAINT fk_cliente_coddireccion FOREIGN KEY (codDireccion) REFERENCES direccion (codDireccion) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_cliente_codprovincia FOREIGN KEY (codProvincia) REFERENCES provincia (codProvincia) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_cliente_codmunicipio FOREIGN KEY (codMunicipio) REFERENCES municipio (codMunicipio) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_cliente_codsector FOREIGN KEY (codSector) REFERENCES sector (codSector) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_cliente_codcalle FOREIGN KEY (codCalle) REFERENCES calle (codCalle) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_cliente_codtipodocumento FOREIGN KEY (codTipoDocumento) REFERENCES tipoDocumento (codTipoDocumento) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_cliente_codplazo FOREIGN KEY (codPlazo) REFERENCES plazo (codPlazo) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT uk_cliente_numeroidentificacion UNIQUE (numeroIdentificacion),
  CONSTRAINT chk_cliente_9 CHECK (balance_cliente <= credito_cliente),
  CONSTRAINT chk_cliente_10 CHECK (credito_cliente >= 0)
) ENGINE=InnoDB;

-- Suplidores (proveedores) de la ferretería.
CREATE TABLE suplidor (
  codSuplidor SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  codDireccion INT UNSIGNED NOT NULL,
  codProvincia TINYINT UNSIGNED NOT NULL,
  codMunicipio SMALLINT UNSIGNED NOT NULL,
  codSector MEDIUMINT UNSIGNED NOT NULL,
  codCalle MEDIUMINT UNSIGNED NOT NULL,
  nombreSuplidor VARCHAR(100) NOT NULL,
  RNC VARCHAR(11) NOT NULL,
  nombreContacto VARCHAR(50) NOT NULL,
  apellidoContacto VARCHAR(50) NOT NULL,
  telefonoPrincipalContacto VARCHAR(15) NOT NULL,
  PRIMARY KEY (codSuplidor),
  CONSTRAINT fk_suplidor_coddireccion FOREIGN KEY (codDireccion) REFERENCES direccion (codDireccion) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_suplidor_codprovincia FOREIGN KEY (codProvincia) REFERENCES provincia (codProvincia) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_suplidor_codmunicipio FOREIGN KEY (codMunicipio) REFERENCES municipio (codMunicipio) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_suplidor_codsector FOREIGN KEY (codSector) REFERENCES sector (codSector) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_suplidor_codcalle FOREIGN KEY (codCalle) REFERENCES calle (codCalle) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT uk_suplidor_rnc UNIQUE (RNC)
) ENGINE=InnoDB;

-- Almacenes donde se guarda el inventario.
CREATE TABLE almacen (
  codAlmacen TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreAlmacen VARCHAR(60) NOT NULL,
  codTipoAlmacen TINYINT UNSIGNED NOT NULL,
  codDireccion INT UNSIGNED NOT NULL,
  codProvincia TINYINT UNSIGNED NOT NULL,
  codMunicipio SMALLINT UNSIGNED NOT NULL,
  codSector MEDIUMINT UNSIGNED NOT NULL,
  codCalle MEDIUMINT UNSIGNED NOT NULL,
  PRIMARY KEY (codAlmacen),
  CONSTRAINT fk_almacen_codtipoalmacen FOREIGN KEY (codTipoAlmacen) REFERENCES tipoAlmacen (codTipoAlmacen) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_almacen_coddireccion FOREIGN KEY (codDireccion) REFERENCES direccion (codDireccion) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_almacen_codprovincia FOREIGN KEY (codProvincia) REFERENCES provincia (codProvincia) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_almacen_codmunicipio FOREIGN KEY (codMunicipio) REFERENCES municipio (codMunicipio) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_almacen_codsector FOREIGN KEY (codSector) REFERENCES sector (codSector) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_almacen_codcalle FOREIGN KEY (codCalle) REFERENCES calle (codCalle) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Categorías de producto (Construcción, Pintura, Plomería, Electricidad, Herramientas).
CREATE TABLE CategoriaProducto (
  codCategoriaProducto TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreCategoriaProducto VARCHAR(50) NOT NULL,
  totalProductosCategoria SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (codCategoriaProducto),
  CONSTRAINT uk_categoriaproducto_nombre UNIQUE (nombreCategoriaProducto)
) ENGINE=InnoDB;

-- Unidades de medida o venta (Unidad, Funda, Galón, Rollo, Metro cúbico).
CREATE TABLE MedidaProducto (
  codMedidaProducto TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreMedidaProducto VARCHAR(30) NOT NULL,
  PRIMARY KEY (codMedidaProducto),
  CONSTRAINT uk_medidaproducto_nombre UNIQUE (nombreMedidaProducto)
) ENGINE=InnoDB;

-- Marcas de los productos.
CREATE TABLE marca (
  codMarca SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreMarca VARCHAR(50) NOT NULL,
  TotalProductosMarca SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (codMarca),
  CONSTRAINT uk_marca_nombre UNIQUE (nombreMarca)
) ENGINE=InnoDB;

-- Catálogo de productos con precio y existencia.
CREATE TABLE producto (
  codProducto INT UNSIGNED NOT NULL AUTO_INCREMENT,
  codCategoriaProducto TINYINT UNSIGNED NOT NULL,
  codMedidaProducto TINYINT UNSIGNED NOT NULL,
  descripcionProducto VARCHAR(100) NOT NULL,
  precioVenta DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  existencia DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  existenciaMinima DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  codMarca SMALLINT UNSIGNED NOT NULL,
  codSuplidor SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (codProducto),
  CONSTRAINT fk_producto_codcategoriaproducto FOREIGN KEY (codCategoriaProducto) REFERENCES CategoriaProducto (codCategoriaProducto) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_producto_codmedidaproducto FOREIGN KEY (codMedidaProducto) REFERENCES MedidaProducto (codMedidaProducto) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_producto_11 CHECK (precioVenta >= 0),
  CONSTRAINT chk_producto_12 CHECK (existencia >= 0),
  CONSTRAINT chk_producto_13 CHECK (existenciaMinima >= 0),
  CONSTRAINT fk_producto_codmarca FOREIGN KEY (codMarca) REFERENCES marca (codMarca) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_producto_codsuplidor FOREIGN KEY (codSuplidor) REFERENCES suplidor (codSuplidor) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Tabla puente: productos (y marcas) que puede suministrar cada suplidor y a qué precio.
CREATE TABLE Inventario_Suplidor (
  codSuplidor SMALLINT UNSIGNED NOT NULL,
  codProducto INT UNSIGNED NOT NULL,
  codMarca SMALLINT UNSIGNED NOT NULL,
  precioCompra DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (codSuplidor, codProducto, codMarca),
  CONSTRAINT fk_inventario_suplidor_codsuplidor FOREIGN KEY (codSuplidor) REFERENCES suplidor (codSuplidor) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_inventario_suplidor_codproducto FOREIGN KEY (codProducto) REFERENCES producto (codProducto) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_inventario_suplidor_codmarca FOREIGN KEY (codMarca) REFERENCES marca (codMarca) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_inventario_suplidor_14 CHECK (precioCompra >= 0)
) ENGINE=InnoDB;

-- Existencia de cada producto por almacén.
CREATE TABLE inventario_almacen (
  codAlmacen TINYINT UNSIGNED NOT NULL,
  codProducto INT UNSIGNED NOT NULL,
  codMarca SMALLINT UNSIGNED NOT NULL,
  existencia_actual DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (codAlmacen, codProducto, codMarca),
  CONSTRAINT fk_inventario_almacen_codalmacen FOREIGN KEY (codAlmacen) REFERENCES almacen (codAlmacen) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_inventario_almacen_codproducto FOREIGN KEY (codProducto) REFERENCES producto (codProducto) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_inventario_almacen_codmarca FOREIGN KEY (codMarca) REFERENCES marca (codMarca) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_inventario_almacen_15 CHECK (existencia_actual >= 0)
) ENGINE=InnoDB;

-- Catálogo de descuentos disponibles (porcentaje).
CREATE TABLE descuentos (
  codDescuento SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  valorDescuento DECIMAL(5,2) NOT NULL,
  descripcionDescuento VARCHAR(100) NOT NULL,
  PRIMARY KEY (codDescuento),
  CONSTRAINT chk_descuentos_16 CHECK (valorDescuento > 0 AND valorDescuento <= 100)
) ENGINE=InnoDB;

-- Facturas de venta (encabezado).
CREATE TABLE factura (
  numFactura INT UNSIGNED NOT NULL AUTO_INCREMENT,
  codCliente INT UNSIGNED NOT NULL,
  codEmpleado SMALLINT UNSIGNED NOT NULL,
  codEstadoFactura TINYINT UNSIGNED NOT NULL DEFAULT 1,
  codCondicionPago TINYINT UNSIGNED NOT NULL,
  codSucursal TINYINT UNSIGNED NOT NULL,
  NCF CHAR(11) NOT NULL,
  fechaFactura DATE NOT NULL DEFAULT (CURRENT_DATE),
  subtotal DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  totalDescuentoAplicado DECIMAL(5,2) NOT NULL DEFAULT 0.00,
  tasaItbis DECIMAL(5,2) NOT NULL DEFAULT 18.00,
  itbis DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  monto_total DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (numFactura),
  CONSTRAINT fk_factura_codcliente FOREIGN KEY (codCliente) REFERENCES cliente (codCliente) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_factura_codempleado FOREIGN KEY (codEmpleado) REFERENCES empleado (codEmpleado) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_factura_codestadofactura FOREIGN KEY (codEstadoFactura) REFERENCES estadoFactura (codEstadoFactura) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_factura_codcondicionpago FOREIGN KEY (codCondicionPago) REFERENCES condicionPago (codCondicionPago) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_factura_codsucursal FOREIGN KEY (codSucursal) REFERENCES sucursal (codSucursal) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT uk_factura_ncf UNIQUE (NCF),
  CONSTRAINT fk_factura_ncf FOREIGN KEY (NCF) REFERENCES ComprobanteFiscal (NCF) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_factura_17 CHECK (totalDescuentoAplicado BETWEEN 0 AND 100),
  CONSTRAINT chk_factura_tasaitbis CHECK (tasaItbis BETWEEN 0 AND 100),
  CONSTRAINT chk_factura_montos CHECK (subtotal >= 0 AND itbis >= 0 AND monto_total >= 0)
) ENGINE=InnoDB;

-- Líneas de producto de cada factura.
CREATE TABLE detalle_factura (
  numFactura INT UNSIGNED NOT NULL,
  codProducto INT UNSIGNED NOT NULL,
  codMarca SMALLINT UNSIGNED NOT NULL,
  codCategoriaProducto TINYINT UNSIGNED NOT NULL,
  codMedidaProducto TINYINT UNSIGNED NOT NULL,
  cantidad DECIMAL(10,2) NOT NULL,
  precioVenta DECIMAL(10,2) NOT NULL,
  importe DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (numFactura, codProducto, codMarca),
  CONSTRAINT fk_detalle_factura_numfactura FOREIGN KEY (numFactura) REFERENCES factura (numFactura) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_detalle_factura_codproducto FOREIGN KEY (codProducto) REFERENCES producto (codProducto) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_detalle_factura_codmarca FOREIGN KEY (codMarca) REFERENCES marca (codMarca) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_detalle_factura_codcategoriaproducto FOREIGN KEY (codCategoriaProducto) REFERENCES CategoriaProducto (codCategoriaProducto) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_detalle_factura_codmedidaproducto FOREIGN KEY (codMedidaProducto) REFERENCES MedidaProducto (codMedidaProducto) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_detalle_factura_18 CHECK (cantidad > 0),
  CONSTRAINT chk_detalle_factura_19 CHECK (precioVenta >= 0)
) ENGINE=InnoDB;

-- Descuentos aplicados a cada factura (con valor histórico).
CREATE TABLE Descuentos_Aplicados (
  numFactura INT UNSIGNED NOT NULL,
  codDescuento SMALLINT UNSIGNED NOT NULL,
  valorDescuento DECIMAL(5,2) NOT NULL,
  PRIMARY KEY (numFactura, codDescuento),
  CONSTRAINT fk_descuentos_aplicados_numfactura FOREIGN KEY (numFactura) REFERENCES factura (numFactura) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_descuentos_aplicados_coddescuento FOREIGN KEY (codDescuento) REFERENCES descuentos (codDescuento) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_descuentos_aplicados_20 CHECK (valorDescuento > 0 AND valorDescuento <= 100)
) ENGINE=InnoDB;

-- Pagos recibidos por facturas de venta.
CREATE TABLE Pago (
  numeroPago INT UNSIGNED NOT NULL AUTO_INCREMENT,
  numFactura INT UNSIGNED NOT NULL,
  codBanco TINYINT UNSIGNED NULL DEFAULT NULL,
  codFormaDePago TINYINT UNSIGNED NOT NULL,
  fechaPago DATE NOT NULL DEFAULT (CURRENT_DATE),
  referencia VARCHAR(30) NULL DEFAULT NULL,
  montoTotal DECIMAL(14,2) NOT NULL,
  codEmpleado SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (numeroPago),
  CONSTRAINT fk_pago_numfactura FOREIGN KEY (numFactura) REFERENCES factura (numFactura) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_pago_codbanco FOREIGN KEY (codBanco) REFERENCES banco (codBanco) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_pago_codformadepago FOREIGN KEY (codFormaDePago) REFERENCES formaDePago (codFormaDePago) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_pago_21 CHECK (montoTotal > 0),
  CONSTRAINT fk_pago_codempleado FOREIGN KEY (codEmpleado) REFERENCES empleado (codEmpleado) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Compras (órdenes) a suplidores.
CREATE TABLE compra (
  numeroCompra INT UNSIGNED NOT NULL AUTO_INCREMENT,
  codEmpleado SMALLINT UNSIGNED NOT NULL,
  codSuplidor SMALLINT UNSIGNED NOT NULL,
  codEstadoCompra TINYINT UNSIGNED NOT NULL DEFAULT 1,
  codSucursal TINYINT UNSIGNED NOT NULL,
  fechaCompra DATE NOT NULL DEFAULT (CURRENT_DATE),
  totalCompra DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (numeroCompra),
  CONSTRAINT fk_compra_codempleado FOREIGN KEY (codEmpleado) REFERENCES empleado (codEmpleado) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_compra_codsuplidor FOREIGN KEY (codSuplidor) REFERENCES suplidor (codSuplidor) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_compra_codestadocompra FOREIGN KEY (codEstadoCompra) REFERENCES EstadoCompra (codEstadoCompra) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_compra_codsucursal FOREIGN KEY (codSucursal) REFERENCES sucursal (codSucursal) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Líneas de producto de cada compra.
CREATE TABLE detalle_compra (
  numeroCompra INT UNSIGNED NOT NULL,
  codProducto INT UNSIGNED NOT NULL,
  cantidad DECIMAL(10,2) NOT NULL,
  precioCompra DECIMAL(10,2) NOT NULL,
  importe DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (numeroCompra, codProducto),
  CONSTRAINT fk_detalle_compra_numerocompra FOREIGN KEY (numeroCompra) REFERENCES compra (numeroCompra) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_detalle_compra_codproducto FOREIGN KEY (codProducto) REFERENCES producto (codProducto) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_detalle_compra_22 CHECK (cantidad > 0),
  CONSTRAINT chk_detalle_compra_23 CHECK (precioCompra >= 0)
) ENGINE=InnoDB;

-- Facturas recibidas de suplidores por una compra.
CREATE TABLE factura_compra (
  numFacturaCompra INT UNSIGNED NOT NULL AUTO_INCREMENT,
  numeroCompra INT UNSIGNED NOT NULL,
  codSuplidor SMALLINT UNSIGNED NOT NULL,
  codEstadoCompra TINYINT UNSIGNED NOT NULL DEFAULT 1,
  codSucursal TINYINT UNSIGNED NOT NULL,
  codCondicionPago TINYINT UNSIGNED NOT NULL,
  fechaFacturaCompra DATE NOT NULL DEFAULT (CURRENT_DATE),
  totalCompra DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  totalImpuestos DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  totalFacturaCompra DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (numFacturaCompra),
  CONSTRAINT fk_factura_compra_numerocompra FOREIGN KEY (numeroCompra) REFERENCES compra (numeroCompra) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_factura_compra_codsuplidor FOREIGN KEY (codSuplidor) REFERENCES suplidor (codSuplidor) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_factura_compra_codestadocompra FOREIGN KEY (codEstadoCompra) REFERENCES EstadoCompra (codEstadoCompra) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_factura_compra_codsucursal FOREIGN KEY (codSucursal) REFERENCES sucursal (codSucursal) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_factura_compra_codcondicionpago FOREIGN KEY (codCondicionPago) REFERENCES condicionPago (codCondicionPago) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Catálogo de impuestos (ITBIS, etc.).
CREATE TABLE Impuesto (
  codImpuesto TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreImpuesto VARCHAR(40) NOT NULL,
  valorImpuesto DECIMAL(5,2) NOT NULL,
  PRIMARY KEY (codImpuesto),
  CONSTRAINT uk_impuesto_nombre UNIQUE (nombreImpuesto),
  CONSTRAINT chk_impuesto_24 CHECK (valorImpuesto >= 0 AND valorImpuesto <= 100)
) ENGINE=InnoDB;

-- Impuestos aplicados a cada factura de compra.
CREATE TABLE Impuestos_Aplicados (
  numFacturaCompra INT UNSIGNED NOT NULL,
  codImpuesto TINYINT UNSIGNED NOT NULL,
  PRIMARY KEY (numFacturaCompra, codImpuesto),
  CONSTRAINT fk_impuestos_aplicados_numfacturacompra FOREIGN KEY (numFacturaCompra) REFERENCES factura_compra (numFacturaCompra) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_impuestos_aplicados_codimpuesto FOREIGN KEY (codImpuesto) REFERENCES Impuesto (codImpuesto) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Cuentas por cobrar generadas por facturas a crédito.
CREATE TABLE cuentas_por_cobrar (
  numeroCuentaPorCobrar INT UNSIGNED NOT NULL AUTO_INCREMENT,
  numFactura INT UNSIGNED NOT NULL,
  codEstadoCxC TINYINT UNSIGNED NOT NULL DEFAULT 1,
  codCliente INT UNSIGNED NOT NULL,
  codPlazo TINYINT UNSIGNED NOT NULL,
  fecha_registro DATE NOT NULL DEFAULT (CURRENT_DATE),
  fecha_vencimiento DATE NOT NULL,
  montoPendiente DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  monto_total DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (numeroCuentaPorCobrar),
  CONSTRAINT uk_cuentas_por_cobrar_numfactura UNIQUE (numFactura),
  CONSTRAINT chk_cuentas_por_cobrar_pendiente CHECK (montoPendiente >= 0 AND montoPendiente <= monto_total),
  CONSTRAINT fk_cuentas_por_cobrar_numfactura FOREIGN KEY (numFactura) REFERENCES factura (numFactura) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_cuentas_por_cobrar_codestadocxc FOREIGN KEY (codEstadoCxC) REFERENCES EstadoCxC (codEstadoCxC) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_cuentas_por_cobrar_codcliente FOREIGN KEY (codCliente) REFERENCES cliente (codCliente) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_cuentas_por_cobrar_codplazo FOREIGN KEY (codPlazo) REFERENCES plazo (codPlazo) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Cobros (abonos) hechos a las cuentas por cobrar.
-- codEmpleado = quien recibió el cobro (S7); NULL cuando se recibió en "Caja" sin persona asociada.
CREATE TABLE cobro (
  codCobro INT UNSIGNED NOT NULL AUTO_INCREMENT,
  numeroCuentaPorCobrar INT UNSIGNED NOT NULL,
  codFormaDePago TINYINT UNSIGNED NOT NULL,
  codBanco TINYINT UNSIGNED NULL DEFAULT NULL,
  referenciaCobro VARCHAR(30) NULL DEFAULT NULL,
  descripcionCobro VARCHAR(100) NULL DEFAULT NULL,
  fechaPagoCobro DATE NOT NULL DEFAULT (CURRENT_DATE),
  montoPagoCobro DECIMAL(14,2) NOT NULL,
  codEmpleado SMALLINT UNSIGNED NULL DEFAULT NULL,
  PRIMARY KEY (codCobro),
  CONSTRAINT fk_cobro_codempleado FOREIGN KEY (codEmpleado) REFERENCES empleado (codEmpleado) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_cobro_numerocuentaporcobrar FOREIGN KEY (numeroCuentaPorCobrar) REFERENCES cuentas_por_cobrar (numeroCuentaPorCobrar) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_cobro_codformadepago FOREIGN KEY (codFormaDePago) REFERENCES formaDePago (codFormaDePago) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_cobro_codbanco FOREIGN KEY (codBanco) REFERENCES banco (codBanco) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_cobro_25 CHECK (montoPagoCobro > 0)
) ENGINE=InnoDB;

-- Cuentas por pagar generadas por facturas de compra a crédito.
CREATE TABLE cuentas_por_pagar (
  numeroCuentaPorPagar INT UNSIGNED NOT NULL AUTO_INCREMENT,
  numFacturaCompra INT UNSIGNED NOT NULL,
  codEstadoCxP TINYINT UNSIGNED NOT NULL DEFAULT 1,
  fecha_registro DATE NOT NULL DEFAULT (CURRENT_DATE),
  fecha_vencimiento DATE NOT NULL,
  montoPendiente DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  totalFacturaCompra DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (numeroCuentaPorPagar),
  CONSTRAINT uk_cuentas_por_pagar_numfacturacompra UNIQUE (numFacturaCompra),
  CONSTRAINT chk_cuentas_por_pagar_pendiente CHECK (montoPendiente >= 0 AND montoPendiente <= totalFacturaCompra),
  CONSTRAINT fk_cuentas_por_pagar_numfacturacompra FOREIGN KEY (numFacturaCompra) REFERENCES factura_compra (numFacturaCompra) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_cuentas_por_pagar_codestadocxp FOREIGN KEY (codEstadoCxP) REFERENCES EstadoCxP (codEstadoCxP) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Pagos de facturas de compra (contado) a suplidores.
CREATE TABLE pagoFC (
  numPagoFC INT UNSIGNED NOT NULL AUTO_INCREMENT,
  numFacturaCompra INT UNSIGNED NOT NULL,
  codBanco TINYINT UNSIGNED NULL DEFAULT NULL,
  codFormaDePago TINYINT UNSIGNED NOT NULL,
  fechaPagoFC DATE NOT NULL DEFAULT (CURRENT_DATE),
  referenciaPagoFC VARCHAR(30) NULL DEFAULT NULL,
  montoTotalPagoFC DECIMAL(14,2) NOT NULL,
  PRIMARY KEY (numPagoFC),
  CONSTRAINT fk_pagofc_numfacturacompra FOREIGN KEY (numFacturaCompra) REFERENCES factura_compra (numFacturaCompra) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_pagofc_codbanco FOREIGN KEY (codBanco) REFERENCES banco (codBanco) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_pagofc_codformadepago FOREIGN KEY (codFormaDePago) REFERENCES formaDePago (codFormaDePago) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_pagofc_26 CHECK (montoTotalPagoFC > 0)
) ENGINE=InnoDB;

-- Pagos (abonos) a las cuentas por pagar.
CREATE TABLE PagoCxP (
  codPagoCxP INT UNSIGNED NOT NULL AUTO_INCREMENT,
  numeroCuentaPorPagar INT UNSIGNED NOT NULL,
  codFormaDePago TINYINT UNSIGNED NOT NULL,
  codBanco TINYINT UNSIGNED NULL DEFAULT NULL,
  descripcion VARCHAR(100) NULL DEFAULT NULL,
  referenciaPagoCxP VARCHAR(30) NULL DEFAULT NULL,
  fechaPagoCxP DATE NOT NULL DEFAULT (CURRENT_DATE),
  montoPagoCxP DECIMAL(14,2) NOT NULL,
  codEmpleado SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (codPagoCxP),
  CONSTRAINT fk_pagocxp_numerocuentaporpagar FOREIGN KEY (numeroCuentaPorPagar) REFERENCES cuentas_por_pagar (numeroCuentaPorPagar) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_pagocxp_codformadepago FOREIGN KEY (codFormaDePago) REFERENCES formaDePago (codFormaDePago) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_pagocxp_codbanco FOREIGN KEY (codBanco) REFERENCES banco (codBanco) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_pagocxp_27 CHECK (montoPagoCxP > 0),
  CONSTRAINT fk_pagocxp_codempleado FOREIGN KEY (codEmpleado) REFERENCES empleado (codEmpleado) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Movimientos de inventario (encabezado).
CREATE TABLE movimiento_inventario (
  codMovimiento INT UNSIGNED NOT NULL AUTO_INCREMENT,
  codAlmacen TINYINT UNSIGNED NOT NULL,
  codEmpleado SMALLINT UNSIGNED NOT NULL,
  codSucursal TINYINT UNSIGNED NOT NULL,
  codTipoMovimiento TINYINT UNSIGNED NOT NULL,
  fecha_movimiento DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  observacion VARCHAR(200) NULL DEFAULT NULL,
  PRIMARY KEY (codMovimiento),
  CONSTRAINT fk_movimiento_inventario_codalmacen FOREIGN KEY (codAlmacen) REFERENCES almacen (codAlmacen) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_movimiento_inventario_codempleado FOREIGN KEY (codEmpleado) REFERENCES empleado (codEmpleado) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_movimiento_inventario_codsucursal FOREIGN KEY (codSucursal) REFERENCES sucursal (codSucursal) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_movimiento_inventario_codtipomovimiento FOREIGN KEY (codTipoMovimiento) REFERENCES tipoMovimiento (codTipoMovimiento) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Productos incluidos en cada movimiento de inventario.
CREATE TABLE detalle_movimiento (
  codMovimiento INT UNSIGNED NOT NULL,
  codProducto INT UNSIGNED NOT NULL,
  codMarca SMALLINT UNSIGNED NOT NULL,
  cantidad DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (codMovimiento, codProducto, codMarca),
  CONSTRAINT fk_detalle_movimiento_codmovimiento FOREIGN KEY (codMovimiento) REFERENCES movimiento_inventario (codMovimiento) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_detalle_movimiento_codproducto FOREIGN KEY (codProducto) REFERENCES producto (codProducto) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_detalle_movimiento_codmarca FOREIGN KEY (codMarca) REFERENCES marca (codMarca) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_detalle_movimiento_28 CHECK (cantidad > 0)
) ENGINE=InnoDB;

-- Nóminas por período de pago.
CREATE TABLE nomina (
  codNomina SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  codEstado_nomina TINYINT UNSIGNED NOT NULL,
  fecha_inicio_periodo DATE NOT NULL,
  fecha_fin_periodo DATE NOT NULL,
  fechaPagadaNomina DATE NULL DEFAULT NULL,
  subtotalNomina DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  montoTotalNomina DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  totalDeduccionPorcentaje DECIMAL(5,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (codNomina),
  CONSTRAINT fk_nomina_codestado_nomina FOREIGN KEY (codEstado_nomina) REFERENCES estadoNomina (codEstado_nomina) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_nomina_29 CHECK (fecha_fin_periodo >= fecha_inicio_periodo)
) ENGINE=InnoDB;

-- Pago de cada empleado dentro de una nómina.
CREATE TABLE detalle_nomina (
  codEmpleado SMALLINT UNSIGNED NOT NULL,
  codNomina SMALLINT UNSIGNED NOT NULL,
  codCargo TINYINT UNSIGNED NOT NULL,
  totalIngresosDeducidos DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  salarioBruto DECIMAL(12,2) NOT NULL,
  salarioNeto DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (codEmpleado, codNomina),
  CONSTRAINT fk_detalle_nomina_codempleado FOREIGN KEY (codEmpleado) REFERENCES empleado (codEmpleado) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_detalle_nomina_codnomina FOREIGN KEY (codNomina) REFERENCES nomina (codNomina) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_detalle_nomina_codcargo FOREIGN KEY (codCargo) REFERENCES cargo (codCargo) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_detalle_nomina_30 CHECK (salarioBruto >= 0)
) ENGINE=InnoDB;

-- Catálogo de deducciones de nómina (porcentaje).
CREATE TABLE deduccion (
  codDeduccion TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreDeduccion VARCHAR(50) NOT NULL,
  valorDeduccion DECIMAL(5,2) NOT NULL,
  PRIMARY KEY (codDeduccion),
  CONSTRAINT uk_deduccion_nombre UNIQUE (nombreDeduccion),
  CONSTRAINT chk_deduccion_31 CHECK (valorDeduccion >= 0 AND valorDeduccion <= 100)
) ENGINE=InnoDB;

-- Deducciones aplicadas a cada nómina (con valor histórico).
CREATE TABLE deduccion_nomina (
  codNomina SMALLINT UNSIGNED NOT NULL,
  codDeduccion TINYINT UNSIGNED NOT NULL,
  valorDeduccion DECIMAL(5,2) NOT NULL,
  PRIMARY KEY (codNomina, codDeduccion),
  CONSTRAINT fk_deduccion_nomina_codnomina FOREIGN KEY (codNomina) REFERENCES nomina (codNomina) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_deduccion_nomina_coddeduccion FOREIGN KEY (codDeduccion) REFERENCES deduccion (codDeduccion) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_deduccion_nomina_32 CHECK (valorDeduccion >= 0 AND valorDeduccion <= 100)
) ENGINE=InnoDB;

-- Tipos de bono.
CREATE TABLE TipoBono (
  codTipoBono TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombreBono VARCHAR(50) NOT NULL,
  PRIMARY KEY (codTipoBono),
  CONSTRAINT uk_tipobono_nombre UNIQUE (nombreBono)
) ENGINE=InnoDB;

-- Catálogo de bonos (cada bono pertenece a un tipo de bono).
CREATE TABLE Bono (
  codBono TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  codTipoBono TINYINT UNSIGNED NOT NULL,
  descripcionBono VARCHAR(100) NOT NULL,
  valorBono DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (codBono),
  CONSTRAINT fk_bono_codtipobono FOREIGN KEY (codTipoBono) REFERENCES TipoBono (codTipoBono) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_bono_33 CHECK (valorBono >= 0)
) ENGINE=InnoDB;

-- Bonos entregados a cada empleado.
CREATE TABLE empleado_bono (
  codEmpleado SMALLINT UNSIGNED NOT NULL,
  codBono TINYINT UNSIGNED NOT NULL,
  fechaEntregaBono DATE NOT NULL,
  valorBono DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (codEmpleado, codBono, fechaEntregaBono),
  CONSTRAINT fk_empleado_bono_codempleado FOREIGN KEY (codEmpleado) REFERENCES empleado (codEmpleado) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_empleado_bono_codbono FOREIGN KEY (codBono) REFERENCES Bono (codBono) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_empleado_bono_34 CHECK (valorBono >= 0)
) ENGINE=InnoDB;

-- ============================================================
--  Datos iniciales de catálogos
-- ============================================================
INSERT INTO tipoComprobante (codTipoComprobante, nombreTipoComprobante) VALUES
 (1,'Factura de Crédito Fiscal'),(2,'Factura de Consumo'),(3,'Nota de Débito'),(4,'Nota de Crédito'),
 (11,'Comprobante de Compras'),(12,'Registro Único de Ingresos'),(13,'Comprobante para Gastos Menores'),
 (14,'Regímenes Especiales'),(15,'Gubernamental'),(16,'Exportaciones'),(17,'Pagos al Exterior');
INSERT INTO tipoDocumento (nombreTipoDocumento) VALUES ('Cédula'),('RNC'),('Pasaporte');
INSERT INTO plazo (diasPlazo) VALUES (15),(30),(45),(60),(90);
INSERT INTO condicionPago (nombreCondicionPago) VALUES ('Contado'),('Crédito');
INSERT INTO formaDePago (nombreFormaDePago) VALUES ('Efectivo'),('Tarjeta'),('Transferencia'),('Cheque');
INSERT INTO estadoFactura (nombreEstadoFactura) VALUES ('Pendiente'),('Abonada'),('Pagada'),('Anulada');
INSERT INTO EstadoCompra (nombreEstadoCompra) VALUES ('Pendiente'),('Recibida'),('Pagada'),('Anulada');
INSERT INTO EstadoNCF (nombreEstadoNCF) VALUES ('Disponible'),('Utilizado'),('Anulado'),('Vencido');
INSERT INTO EstadoCxC (nomEstadoCxC) VALUES ('Vigente'),('Vencida'),('Pagada'),('Anulada');
INSERT INTO EstadoCxP (nomEstadoCxP) VALUES ('Vigente'),('Vencida'),('Pagada'),('Anulada');
INSERT INTO estadoNomina (nombreEstado_nomina) VALUES ('Abierta'),('Cerrada');
INSERT INTO tipoMovimiento (nombreTipoMovimiento, signo) VALUES
 ('Entrada por compra',1),('Salida por venta',-1),('Transferencia de entrada',1),('Transferencia de salida',-1),
 ('Ajuste positivo',1),('Ajuste negativo',-1),('Devolución de cliente',1);
INSERT INTO tipoAlmacen (nombreTipoAlmacen) VALUES ('Almacén principal'),('Patio de materiales');
INSERT INTO Impuesto (nombreImpuesto, valorImpuesto) VALUES ('ITBIS',18.00);
INSERT INTO marca (nombreMarca) VALUES ('Genérica');
INSERT INTO MedidaProducto (nombreMedidaProducto) VALUES ('Unidad'),('Funda'),('Galón'),('Rollo'),('Metro cúbico');
INSERT INTO CategoriaProducto (nombreCategoriaProducto) VALUES ('Construcción'),('Pintura'),('Plomería'),('Electricidad'),('Herramientas');
-- ============================================================
--  TRIGGERS, FUNCIONES Y PROCEDIMIENTOS
--  Patrón usado: los campos calculados (totales, saldos, estados,
--  existencias) se recalculan en el BEFORE UPDATE de la tabla dueña
--  a partir de sus tablas hijas. Cuando cambia una hija, su trigger
--  "toca" la fila del padre (UPDATE ... SET x = x) para que se
--  recalcule. Así ningún total puede quedar desactualizado ni
--  escribirse a mano.
-- ============================================================
DELIMITER $$

-- ------------------------------------------------------------
--  1. Cadena geográfica (desnormalización controlada, PDF 4.1 y 4.2)
-- ------------------------------------------------------------
CREATE TRIGGER trg_sector_bi BEFORE INSERT ON sector FOR EACH ROW
BEGIN
  SET NEW.codProvincia = (SELECT codProvincia FROM municipio WHERE codMunicipio = NEW.codMunicipio);
END$$
CREATE TRIGGER trg_sector_bu BEFORE UPDATE ON sector FOR EACH ROW
BEGIN
  SET NEW.codProvincia = (SELECT codProvincia FROM municipio WHERE codMunicipio = NEW.codMunicipio);
END$$

CREATE TRIGGER trg_calle_bi BEFORE INSERT ON calle FOR EACH ROW
BEGIN
  SET NEW.codMunicipio = (SELECT codMunicipio FROM sector WHERE codSector = NEW.codSector);
  SET NEW.codProvincia = (SELECT codProvincia FROM sector WHERE codSector = NEW.codSector);
END$$
CREATE TRIGGER trg_calle_bu BEFORE UPDATE ON calle FOR EACH ROW
BEGIN
  SET NEW.codMunicipio = (SELECT codMunicipio FROM sector WHERE codSector = NEW.codSector);
  SET NEW.codProvincia = (SELECT codProvincia FROM sector WHERE codSector = NEW.codSector);
END$$

-- La dirección toma sector/municipio/provincia de su componente más específico.
CREATE TRIGGER trg_direccion_bi BEFORE INSERT ON direccion FOR EACH ROW
BEGIN
  IF NEW.codCalle IS NOT NULL THEN
    SET NEW.codSector = (SELECT codSector FROM calle WHERE codCalle = NEW.codCalle);
  SET NEW.codMunicipio = (SELECT codMunicipio FROM calle WHERE codCalle = NEW.codCalle);
  SET NEW.codProvincia = (SELECT codProvincia FROM calle WHERE codCalle = NEW.codCalle);
  ELSEIF NEW.codSector IS NOT NULL THEN
    SET NEW.codMunicipio = (SELECT codMunicipio FROM sector WHERE codSector = NEW.codSector);
  SET NEW.codProvincia = (SELECT codProvincia FROM sector WHERE codSector = NEW.codSector);
  ELSEIF NEW.codMunicipio IS NOT NULL THEN
    SET NEW.codProvincia = (SELECT codProvincia FROM municipio WHERE codMunicipio = NEW.codMunicipio);
  END IF;
END$$
CREATE TRIGGER trg_direccion_bu BEFORE UPDATE ON direccion FOR EACH ROW
BEGIN
  IF NEW.codCalle IS NOT NULL THEN
    SET NEW.codSector = (SELECT codSector FROM calle WHERE codCalle = NEW.codCalle);
  SET NEW.codMunicipio = (SELECT codMunicipio FROM calle WHERE codCalle = NEW.codCalle);
  SET NEW.codProvincia = (SELECT codProvincia FROM calle WHERE codCalle = NEW.codCalle);
  ELSEIF NEW.codSector IS NOT NULL THEN
    SET NEW.codMunicipio = (SELECT codMunicipio FROM sector WHERE codSector = NEW.codSector);
  SET NEW.codProvincia = (SELECT codProvincia FROM sector WHERE codSector = NEW.codSector);
  ELSEIF NEW.codMunicipio IS NOT NULL THEN
    SET NEW.codProvincia = (SELECT codProvincia FROM municipio WHERE codMunicipio = NEW.codMunicipio);
  END IF;
END$$

-- Propagación de cambios hacia abajo en la cadena.
CREATE TRIGGER trg_municipio_au AFTER UPDATE ON municipio FOR EACH ROW
BEGIN
  IF NOT (NEW.codProvincia <=> OLD.codProvincia) THEN
    UPDATE sector SET codMunicipio = codMunicipio WHERE codMunicipio = NEW.codMunicipio;
    UPDATE direccion SET codMunicipio = codMunicipio WHERE codMunicipio = NEW.codMunicipio AND codSector IS NULL;
  END IF;
END$$
CREATE TRIGGER trg_sector_au AFTER UPDATE ON sector FOR EACH ROW
BEGIN
  IF NOT (NEW.codMunicipio <=> OLD.codMunicipio AND NEW.codProvincia <=> OLD.codProvincia) THEN
    UPDATE calle SET codSector = codSector WHERE codSector = NEW.codSector;
    UPDATE direccion SET codSector = codSector WHERE codSector = NEW.codSector AND codCalle IS NULL;
  END IF;
END$$
CREATE TRIGGER trg_calle_au AFTER UPDATE ON calle FOR EACH ROW
BEGIN
  IF NOT (NEW.codSector <=> OLD.codSector AND NEW.codMunicipio <=> OLD.codMunicipio AND NEW.codProvincia <=> OLD.codProvincia) THEN
    UPDATE direccion SET codCalle = codCalle WHERE codCalle = NEW.codCalle;
  END IF;
END$$
-- "Un cambio de dirección se propaga automáticamente a las claves copiadas."
CREATE TRIGGER trg_direccion_au AFTER UPDATE ON direccion FOR EACH ROW
BEGIN
  IF NOT (NEW.codCalle <=> OLD.codCalle AND NEW.codSector <=> OLD.codSector
          AND NEW.codMunicipio <=> OLD.codMunicipio AND NEW.codProvincia <=> OLD.codProvincia) THEN
    UPDATE cliente  SET codDireccion = codDireccion WHERE codDireccion = NEW.codDireccion;
    UPDATE suplidor SET codDireccion = codDireccion WHERE codDireccion = NEW.codDireccion;
    UPDATE sucursal SET codDireccion = codDireccion WHERE codDireccion = NEW.codDireccion;
    UPDATE almacen  SET codDireccion = codDireccion WHERE codDireccion = NEW.codDireccion;
  END IF;
END$$

-- Suplidor, sucursal y almacén copian la ubicación desde su dirección.
CREATE TRIGGER trg_suplidor_bi BEFORE INSERT ON suplidor FOR EACH ROW
BEGIN
  SET NEW.codProvincia = (SELECT codProvincia FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codMunicipio = (SELECT codMunicipio FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codSector = (SELECT codSector FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codCalle = (SELECT codCalle FROM direccion WHERE codDireccion = NEW.codDireccion);
END$$
CREATE TRIGGER trg_suplidor_bu BEFORE UPDATE ON suplidor FOR EACH ROW
BEGIN
  SET NEW.codProvincia = (SELECT codProvincia FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codMunicipio = (SELECT codMunicipio FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codSector = (SELECT codSector FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codCalle = (SELECT codCalle FROM direccion WHERE codDireccion = NEW.codDireccion);
END$$
CREATE TRIGGER trg_sucursal_bi BEFORE INSERT ON sucursal FOR EACH ROW
BEGIN
  SET NEW.codProvincia = (SELECT codProvincia FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codMunicipio = (SELECT codMunicipio FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codSector = (SELECT codSector FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codCalle = (SELECT codCalle FROM direccion WHERE codDireccion = NEW.codDireccion);
END$$
CREATE TRIGGER trg_sucursal_bu BEFORE UPDATE ON sucursal FOR EACH ROW
BEGIN
  SET NEW.codProvincia = (SELECT codProvincia FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codMunicipio = (SELECT codMunicipio FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codSector = (SELECT codSector FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codCalle = (SELECT codCalle FROM direccion WHERE codDireccion = NEW.codDireccion);
END$$
CREATE TRIGGER trg_almacen_bi BEFORE INSERT ON almacen FOR EACH ROW
BEGIN
  SET NEW.codProvincia = (SELECT codProvincia FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codMunicipio = (SELECT codMunicipio FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codSector = (SELECT codSector FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codCalle = (SELECT codCalle FROM direccion WHERE codDireccion = NEW.codDireccion);
END$$
CREATE TRIGGER trg_almacen_bu BEFORE UPDATE ON almacen FOR EACH ROW
BEGIN
  SET NEW.codProvincia = (SELECT codProvincia FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codMunicipio = (SELECT codMunicipio FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codSector = (SELECT codSector FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codCalle = (SELECT codCalle FROM direccion WHERE codDireccion = NEW.codDireccion);
END$$

-- ------------------------------------------------------------
--  2. Cliente: documento (S2/RN2), ubicación, totalCompras y balance
-- ------------------------------------------------------------
-- Valida el documento según su tipo: 1 Cédula = 11 dígitos, 2 RNC = 9 dígitos, 3 Pasaporte = 6-20 alfanuméricos.
-- Sin documento solo se admite el cliente genérico (Consumidor final, S1).
CREATE PROCEDURE sp_validar_documento_cliente(IN p_tipo TINYINT UNSIGNED, IN p_numero VARCHAR(20))
BEGIN
  IF (p_tipo IS NULL) <> (p_numero IS NULL) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cliente: el tipo de documento y el número de identificación van juntos (ambos o ninguno).';
  ELSEIF p_tipo = 1 AND p_numero NOT REGEXP '^[0-9]{11}$' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cliente: la cédula debe tener 11 dígitos, sin guiones.';
  ELSEIF p_tipo = 2 AND p_numero NOT REGEXP '^[0-9]{9}$' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cliente: el RNC debe tener 9 dígitos, sin guiones.';
  ELSEIF p_tipo = 3 AND p_numero NOT REGEXP '^[A-Za-z0-9]{6,20}$' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cliente: el pasaporte debe tener entre 6 y 20 caracteres alfanuméricos.';
  END IF;
END$$

CREATE TRIGGER trg_cliente_bi BEFORE INSERT ON cliente FOR EACH ROW
BEGIN
  CALL sp_validar_documento_cliente(NEW.codTipoDocumento, NEW.numeroIdentificacion);
  IF NEW.codDireccion IS NULL THEN
    SET NEW.codProvincia = NULL, NEW.codMunicipio = NULL, NEW.codSector = NULL, NEW.codCalle = NULL;
  ELSE
    SET NEW.codProvincia = (SELECT codProvincia FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codMunicipio = (SELECT codMunicipio FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codSector = (SELECT codSector FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codCalle = (SELECT codCalle FROM direccion WHERE codDireccion = NEW.codDireccion);
  END IF;
  -- Un cliente nuevo no tiene facturas: sus acumulados empiezan en cero.
  SET NEW.totalCompras = 0, NEW.balance_cliente = 0;
END$$

CREATE TRIGGER trg_cliente_bu BEFORE UPDATE ON cliente FOR EACH ROW
BEGIN
  CALL sp_validar_documento_cliente(NEW.codTipoDocumento, NEW.numeroIdentificacion);
  IF NEW.codDireccion IS NULL THEN
    SET NEW.codProvincia = NULL, NEW.codMunicipio = NULL, NEW.codSector = NULL, NEW.codCalle = NULL;
  ELSE
    SET NEW.codProvincia = (SELECT codProvincia FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codMunicipio = (SELECT codMunicipio FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codSector = (SELECT codSector FROM direccion WHERE codDireccion = NEW.codDireccion);
  SET NEW.codCalle = (SELECT codCalle FROM direccion WHERE codDireccion = NEW.codDireccion);
  END IF;
  -- totalCompras = facturado no anulado (RN10); balance = suma de lo pendiente en CxC.
  SET NEW.totalCompras = (SELECT COALESCE(SUM(monto_total), 0) FROM factura WHERE codCliente = NEW.codCliente AND codEstadoFactura <> 4);
  SET NEW.balance_cliente = (SELECT COALESCE(SUM(montoPendiente), 0) FROM cuentas_por_cobrar WHERE codCliente = NEW.codCliente);
  IF NEW.balance_cliente > NEW.credito_cliente THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cliente: la operación excede el límite de crédito del cliente.';
  END IF;
END$$

-- ------------------------------------------------------------
--  3. Comprobantes fiscales (RN13)
-- ------------------------------------------------------------
-- Un rango no puede solaparse con otro del mismo tipo y serie.
CREATE TRIGGER trg_rangocomprobante_bi BEFORE INSERT ON RangoComprobante FOR EACH ROW
BEGIN
  IF EXISTS (SELECT 1 FROM RangoComprobante
             WHERE codTipoComprobante = NEW.codTipoComprobante AND letraSerie = NEW.letraSerie
               AND inicioSecuencia <= NEW.finSecuencia AND finSecuencia >= NEW.inicioSecuencia) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rango de comprobantes: se solapa con un rango existente del mismo tipo y serie.';
  END IF;
END$$
CREATE TRIGGER trg_rangocomprobante_bu BEFORE UPDATE ON RangoComprobante FOR EACH ROW
BEGIN
  IF NEW.codTipoComprobante <> OLD.codTipoComprobante OR NEW.letraSerie <> OLD.letraSerie
     OR NEW.inicioSecuencia <> OLD.inicioSecuencia OR NEW.finSecuencia <> OLD.finSecuencia THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rango de comprobantes: la serie, el tipo y la secuencia no se modifican; solo la validez y si está activo.';
  END IF;
END$$
-- Al autorizar un rango se generan todos sus NCF como Disponibles.
CREATE TRIGGER trg_rangocomprobante_ai AFTER INSERT ON RangoComprobante FOR EACH ROW
BEGIN
  DECLARE n INT UNSIGNED DEFAULT NEW.inicioSecuencia;
  WHILE n <= NEW.finSecuencia DO
    INSERT INTO ComprobanteFiscal (NCF, codRangoComprobante, codEstadoNCF, secuenciaActual, fechaEmision)
    VALUES (CONCAT(NEW.letraSerie, LPAD(NEW.codTipoComprobante, 2, '0'), LPAD(n, 8, '0')), NEW.codRangoComprobante, 1, n, NULL);
    SET n = n + 1;
  END WHILE;
END$$

CREATE TRIGGER trg_comprobantefiscal_bi BEFORE INSERT ON ComprobanteFiscal FOR EACH ROW
BEGIN
  DECLARE v_ok INT DEFAULT 0;
  SELECT COUNT(*) INTO v_ok FROM RangoComprobante r
   WHERE r.codRangoComprobante = NEW.codRangoComprobante
     AND NEW.secuenciaActual BETWEEN r.inicioSecuencia AND r.finSecuencia
     AND NEW.NCF = CONCAT(r.letraSerie, LPAD(r.codTipoComprobante, 2, '0'), LPAD(NEW.secuenciaActual, 8, '0'));
  IF v_ok = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NCF: no corresponde a la serie, el tipo o la secuencia de su rango.';
  END IF;
END$$
CREATE TRIGGER trg_comprobantefiscal_bu BEFORE UPDATE ON ComprobanteFiscal FOR EACH ROW
BEGIN
  IF NEW.NCF <> OLD.NCF OR NEW.codRangoComprobante <> OLD.codRangoComprobante OR NEW.secuenciaActual <> OLD.secuenciaActual THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NCF: el número, el rango y la secuencia no se modifican.';
  END IF;
  IF OLD.codEstadoNCF IN (2, 3) AND NEW.codEstadoNCF <> OLD.codEstadoNCF
     AND NOT (OLD.codEstadoNCF = 2 AND NEW.codEstadoNCF = 3) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NCF: un comprobante utilizado o anulado no vuelve a quedar disponible.';
  END IF;
END$$

-- Devuelve el próximo NCF disponible de un tipo (1 = Crédito Fiscal, 2 = Consumo...) válido a una fecha.
CREATE FUNCTION fn_siguiente_ncf(p_tipo TINYINT UNSIGNED, p_fecha DATE) RETURNS CHAR(11)
READS SQL DATA
BEGIN
  DECLARE v_ncf CHAR(11) DEFAULT NULL;
  SELECT c.NCF INTO v_ncf
    FROM ComprobanteFiscal c JOIN RangoComprobante r ON r.codRangoComprobante = c.codRangoComprobante
   WHERE r.codTipoComprobante = p_tipo AND r.activo = 1
     AND (r.fechaValidez IS NULL OR r.fechaValidez >= p_fecha) AND c.codEstadoNCF = 1
   ORDER BY r.codRangoComprobante, c.secuenciaActual LIMIT 1;
  RETURN v_ncf;
END$$

-- ------------------------------------------------------------
--  4. Factura de venta (RN5-RN13)
-- ------------------------------------------------------------
CREATE TRIGGER trg_factura_bi BEFORE INSERT ON factura FOR EACH ROW
BEGIN
  DECLARE v_estado_ncf, v_tipo_ncf TINYINT UNSIGNED;
  DECLARE v_activo BOOLEAN;
  DECLARE v_validez DATE;
  DECLARE v_doc VARCHAR(20);
  DECLARE v_plazo TINYINT UNSIGNED;
  DECLARE v_credito DECIMAL(14,2);

  IF NEW.fechaFactura IS NULL THEN SET NEW.fechaFactura = CURRENT_DATE; END IF;

  IF NOT EXISTS (SELECT 1 FROM cliente WHERE codCliente = NEW.codCliente AND estaActivo = 1) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura: el cliente no existe o está inactivo.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM empleado WHERE codEmpleado = NEW.codEmpleado AND estaActivo = 1) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura: el vendedor no existe o está inactivo.';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM sucursal WHERE codSucursal = NEW.codSucursal AND estaActiva = 1) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura: la sucursal no existe o está inactiva.';
  END IF;

  -- El NCF debe estar disponible y su rango activo y vigente a la fecha de la factura.
  SELECT c.codEstadoNCF, r.codTipoComprobante, r.activo, r.fechaValidez
    INTO v_estado_ncf, v_tipo_ncf, v_activo, v_validez
    FROM ComprobanteFiscal c JOIN RangoComprobante r ON r.codRangoComprobante = c.codRangoComprobante
   WHERE c.NCF = NEW.NCF;
  IF v_estado_ncf IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura: el NCF no existe en ningún rango autorizado.';
  ELSEIF v_estado_ncf <> 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura: el NCF no está disponible (ya fue utilizado, anulado o venció).';
  ELSEIF v_activo = 0 OR (v_validez IS NOT NULL AND v_validez < NEW.fechaFactura) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura: el rango del NCF está inactivo o vencido a la fecha de la factura.';
  END IF;

  SELECT numeroIdentificacion, codPlazo, credito_cliente INTO v_doc, v_plazo, v_credito
    FROM cliente WHERE codCliente = NEW.codCliente;
  -- Crédito fiscal (01) exige un cliente identificado con RNC o cédula.
  IF v_tipo_ncf = 1 AND v_doc IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura: un comprobante de Crédito Fiscal requiere un cliente con RNC o cédula.';
  END IF;
  -- Venta a crédito (RN4/RN7): cliente identificado, con plazo y límite de crédito.
  IF NEW.codCondicionPago = 2 AND (v_doc IS NULL OR v_plazo IS NULL OR v_credito <= 0) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura: el cliente no tiene crédito aprobado (requiere documento, plazo y límite de crédito).';
  END IF;

  -- Toda factura nace Pendiente y en cero; los totales los calculan las líneas.
  SET NEW.codEstadoFactura = 1, NEW.subtotal = 0, NEW.totalDescuentoAplicado = 0, NEW.itbis = 0, NEW.monto_total = 0;
END$$

CREATE TRIGGER trg_factura_ai AFTER INSERT ON factura FOR EACH ROW
BEGIN
  UPDATE ComprobanteFiscal SET codEstadoNCF = 2, fechaEmision = NEW.fechaFactura WHERE NCF = NEW.NCF;
  -- Una venta a crédito abre su cuenta por cobrar (el trigger de CxC completa plazo y vencimiento).
  IF NEW.codCondicionPago = 2 THEN
    INSERT INTO cuentas_por_cobrar (numFactura) VALUES (NEW.numFactura);
  END IF;
END$$

CREATE TRIGGER trg_factura_bu BEFORE UPDATE ON factura FOR EACH ROW
BEGIN
  DECLARE v_base DECIMAL(14,2);
  DECLARE v_pagado DECIMAL(14,2);

  IF NEW.NCF <> OLD.NCF OR NEW.codCliente <> OLD.codCliente OR NEW.codCondicionPago <> OLD.codCondicionPago THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura: el cliente, el NCF y la condición de pago no se modifican; anule la factura y emita otra.';
  END IF;
  IF OLD.codEstadoFactura = 4 AND NEW.codEstadoFactura <> 4 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura: una factura anulada no se puede reactivar.';
  END IF;

  SET v_pagado = (SELECT COALESCE(SUM(montoTotal), 0) FROM Pago WHERE numFactura = NEW.numFactura)
               + (SELECT COALESCE(SUM(co.montoPagoCobro), 0) FROM cobro co
                    JOIN cuentas_por_cobrar c ON c.numeroCuentaPorCobrar = co.numeroCuentaPorCobrar
                   WHERE c.numFactura = NEW.numFactura);
  IF NEW.codEstadoFactura = 4 AND OLD.codEstadoFactura <> 4 AND v_pagado > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura: no se puede anular una factura con pagos o cobros registrados.';
  END IF;

  -- Totales (P17, P19, RN12, RN13): subtotal - descuento + ITBIS.
  SET NEW.subtotal = (SELECT COALESCE(SUM(importe), 0) FROM detalle_factura WHERE numFactura = NEW.numFactura);
  SET NEW.totalDescuentoAplicado = (SELECT LEAST(COALESCE(SUM(valorDescuento), 0), 100) FROM Descuentos_Aplicados WHERE numFactura = NEW.numFactura);
  SET v_base = ROUND(NEW.subtotal * (1 - NEW.totalDescuentoAplicado / 100), 2);
  SET NEW.itbis = ROUND(v_base * NEW.tasaItbis / 100, 2);
  SET NEW.monto_total = v_base + NEW.itbis;

  -- Estado derivado de lo cobrado (P20); "Anulada" es una decisión manual.
  IF NEW.codEstadoFactura <> 4 THEN
    IF v_pagado > NEW.monto_total THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura: lo pagado supera el nuevo total de la factura.';
    END IF;
    SET NEW.codEstadoFactura = CASE WHEN NEW.monto_total > 0 AND v_pagado >= NEW.monto_total THEN 3
                                    WHEN v_pagado > 0 THEN 2
                                    ELSE 1 END;
  END IF;
END$$

CREATE TRIGGER trg_factura_au AFTER UPDATE ON factura FOR EACH ROW
BEGIN
  IF NEW.codEstadoFactura = 4 AND OLD.codEstadoFactura <> 4 THEN
    UPDATE ComprobanteFiscal SET codEstadoNCF = 3 WHERE NCF = NEW.NCF;
  END IF;
  UPDATE cuentas_por_cobrar SET monto_total = NEW.monto_total WHERE numFactura = NEW.numFactura;
  UPDATE cliente SET totalCompras = totalCompras WHERE codCliente = NEW.codCliente;
END$$

CREATE TRIGGER trg_factura_bd BEFORE DELETE ON factura FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura: las facturas no se eliminan; se anulan (RN10).';
END$$

-- Líneas: copian categoría, unidad, marca y precio del catálogo (PDF 4.4 y 4.5) y calculan el importe.
CREATE PROCEDURE sp_validar_factura_editable(IN p_num INT UNSIGNED)
BEGIN
  IF EXISTS (SELECT 1 FROM factura WHERE numFactura = p_num AND codEstadoFactura = 4) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura: una factura anulada no se puede modificar.';
  END IF;
END$$

CREATE TRIGGER trg_detalle_factura_bi BEFORE INSERT ON detalle_factura FOR EACH ROW
BEGIN
  CALL sp_validar_factura_editable(NEW.numFactura);
  SET NEW.codCategoriaProducto = (SELECT codCategoriaProducto FROM producto WHERE codProducto = NEW.codProducto);
  SET NEW.codMedidaProducto = (SELECT codMedidaProducto FROM producto WHERE codProducto = NEW.codProducto);
  SET NEW.codMarca = (SELECT IFNULL(NEW.codMarca, codMarca) FROM producto WHERE codProducto = NEW.codProducto);
  SET NEW.precioVenta = (SELECT IFNULL(NEW.precioVenta, precioVenta) FROM producto WHERE codProducto = NEW.codProducto);
  SET NEW.importe = ROUND(NEW.cantidad * NEW.precioVenta, 2);
END$$
CREATE TRIGGER trg_detalle_factura_bu BEFORE UPDATE ON detalle_factura FOR EACH ROW
BEGIN
  CALL sp_validar_factura_editable(OLD.numFactura);
  IF NEW.numFactura <> OLD.numFactura THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura: una línea no se mueve a otra factura.';
  END IF;
  -- Si se reclasifica el producto en el catálogo, la línea conserva su clasificación; solo se recopia si cambia el producto.
  IF NEW.codProducto <> OLD.codProducto THEN
    SET NEW.codCategoriaProducto = (SELECT codCategoriaProducto FROM producto WHERE codProducto = NEW.codProducto);
  SET NEW.codMedidaProducto = (SELECT codMedidaProducto FROM producto WHERE codProducto = NEW.codProducto);
  END IF;
  SET NEW.importe = ROUND(NEW.cantidad * NEW.precioVenta, 2);
END$$
CREATE TRIGGER trg_detalle_factura_bd BEFORE DELETE ON detalle_factura FOR EACH ROW
BEGIN
  CALL sp_validar_factura_editable(OLD.numFactura);
END$$
CREATE TRIGGER trg_detalle_factura_ai AFTER INSERT ON detalle_factura FOR EACH ROW
  UPDATE factura SET subtotal = subtotal WHERE numFactura = NEW.numFactura$$
CREATE TRIGGER trg_detalle_factura_au AFTER UPDATE ON detalle_factura FOR EACH ROW
  UPDATE factura SET subtotal = subtotal WHERE numFactura = NEW.numFactura$$
CREATE TRIGGER trg_detalle_factura_ad AFTER DELETE ON detalle_factura FOR EACH ROW
  UPDATE factura SET subtotal = subtotal WHERE numFactura = OLD.numFactura$$

-- Descuentos: el valor se copia del catálogo como foto del momento (PDF 4.3).
CREATE TRIGGER trg_descuentos_aplicados_bi BEFORE INSERT ON Descuentos_Aplicados FOR EACH ROW
BEGIN
  CALL sp_validar_factura_editable(NEW.numFactura);
  IF NEW.valorDescuento IS NULL THEN
    SET NEW.valorDescuento = (SELECT valorDescuento FROM descuentos WHERE codDescuento = NEW.codDescuento);
  END IF;
END$$
CREATE TRIGGER trg_descuentos_aplicados_bu BEFORE UPDATE ON Descuentos_Aplicados FOR EACH ROW
BEGIN
  CALL sp_validar_factura_editable(OLD.numFactura);
  IF NEW.numFactura <> OLD.numFactura THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Descuento: no se mueve a otra factura.';
  END IF;
END$$
CREATE TRIGGER trg_descuentos_aplicados_bd BEFORE DELETE ON Descuentos_Aplicados FOR EACH ROW
BEGIN
  CALL sp_validar_factura_editable(OLD.numFactura);
END$$
CREATE TRIGGER trg_descuentos_aplicados_ai AFTER INSERT ON Descuentos_Aplicados FOR EACH ROW
  UPDATE factura SET subtotal = subtotal WHERE numFactura = NEW.numFactura$$
CREATE TRIGGER trg_descuentos_aplicados_au AFTER UPDATE ON Descuentos_Aplicados FOR EACH ROW
  UPDATE factura SET subtotal = subtotal WHERE numFactura = NEW.numFactura$$
CREATE TRIGGER trg_descuentos_aplicados_ad AFTER DELETE ON Descuentos_Aplicados FOR EACH ROW
  UPDATE factura SET subtotal = subtotal WHERE numFactura = OLD.numFactura$$

-- ------------------------------------------------------------
--  5. Pagos de contado (RN8) y totales por forma de pago
-- ------------------------------------------------------------
CREATE PROCEDURE sp_validar_pago(IN p_num INT UNSIGNED, IN p_monto DECIMAL(14,2), IN p_monto_anterior DECIMAL(14,2),
                                 IN p_fecha DATE, IN p_forma TINYINT UNSIGNED, IN p_banco TINYINT UNSIGNED, IN p_ref VARCHAR(30))
BEGIN
  DECLARE v_cond, v_estado TINYINT UNSIGNED;
  DECLARE v_total DECIMAL(14,2);
  DECLARE v_fecha DATE;
  DECLARE v_pagado DECIMAL(14,2);
  SELECT codCondicionPago, codEstadoFactura, monto_total, fechaFactura INTO v_cond, v_estado, v_total, v_fecha
    FROM factura WHERE numFactura = p_num;
  IF v_cond = 2 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pago: las facturas a crédito se pagan con cobros a su cuenta por cobrar.';
  ELSEIF v_estado = 4 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pago: la factura está anulada.';
  ELSEIF p_fecha < v_fecha THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pago: la fecha del pago es anterior a la factura.';
  ELSEIF p_forma = 4 AND (p_banco IS NULL OR p_ref IS NULL) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pago: un pago con cheque requiere banco y referencia.';
  END IF;
  SET v_pagado = (SELECT COALESCE(SUM(montoTotal), 0) FROM Pago WHERE numFactura = p_num) - p_monto_anterior;
  IF v_pagado + p_monto > v_total THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pago: el monto supera lo pendiente de la factura.';
  END IF;
END$$

CREATE TRIGGER trg_pago_bi BEFORE INSERT ON Pago FOR EACH ROW
BEGIN
  IF NEW.fechaPago IS NULL THEN SET NEW.fechaPago = CURRENT_DATE; END IF;
  CALL sp_validar_pago(NEW.numFactura, NEW.montoTotal, 0, NEW.fechaPago, NEW.codFormaDePago, NEW.codBanco, NEW.referencia);
END$$
CREATE TRIGGER trg_pago_bu BEFORE UPDATE ON Pago FOR EACH ROW
BEGIN
  IF NEW.numFactura <> OLD.numFactura THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pago: no se mueve a otra factura.';
  END IF;
  CALL sp_validar_pago(NEW.numFactura, NEW.montoTotal, OLD.montoTotal, NEW.fechaPago, NEW.codFormaDePago, NEW.codBanco, NEW.referencia);
END$$
CREATE TRIGGER trg_pago_ai AFTER INSERT ON Pago FOR EACH ROW
BEGIN
  UPDATE factura SET subtotal = subtotal WHERE numFactura = NEW.numFactura;
  UPDATE formaDePago SET totalPago = totalPago WHERE codFormaDePago = NEW.codFormaDePago;
END$$
CREATE TRIGGER trg_pago_au AFTER UPDATE ON Pago FOR EACH ROW
BEGIN
  UPDATE factura SET subtotal = subtotal WHERE numFactura = NEW.numFactura;
  UPDATE formaDePago SET totalPago = totalPago WHERE codFormaDePago IN (NEW.codFormaDePago, OLD.codFormaDePago);
END$$
CREATE TRIGGER trg_pago_ad AFTER DELETE ON Pago FOR EACH ROW
BEGIN
  UPDATE factura SET subtotal = subtotal WHERE numFactura = OLD.numFactura;
  UPDATE formaDePago SET totalPago = totalPago WHERE codFormaDePago = OLD.codFormaDePago;
END$$

-- Los cuatro totales por forma de pago se recalculan desde sus tablas (PDF 4.15).
CREATE TRIGGER trg_formadepago_bu BEFORE UPDATE ON formaDePago FOR EACH ROW
BEGIN
  SET NEW.totalCobros  = (SELECT COALESCE(SUM(montoPagoCobro), 0)   FROM cobro   WHERE codFormaDePago = NEW.codFormaDePago);
  SET NEW.totalPago    = (SELECT COALESCE(SUM(montoTotal), 0)       FROM Pago    WHERE codFormaDePago = NEW.codFormaDePago);
  SET NEW.totalPagoFC  = (SELECT COALESCE(SUM(montoTotalPagoFC), 0) FROM pagoFC  WHERE codFormaDePago = NEW.codFormaDePago);
  SET NEW.totalPagoCxP = (SELECT COALESCE(SUM(montoPagoCxP), 0)     FROM PagoCxP WHERE codFormaDePago = NEW.codFormaDePago);
END$$
CREATE TRIGGER trg_formadepago_bi BEFORE INSERT ON formaDePago FOR EACH ROW
  SET NEW.totalCobros = 0, NEW.totalPago = 0, NEW.totalPagoFC = 0, NEW.totalPagoCxP = 0$$

-- ------------------------------------------------------------
--  6. Cuentas por cobrar y cobros (RN9, RN14, S4)
-- ------------------------------------------------------------
-- @fecha_corte permite evaluar "Vencida" a otra fecha (ver sp_actualizar_estados); por defecto es hoy.
CREATE TRIGGER trg_cxc_bi BEFORE INSERT ON cuentas_por_cobrar FOR EACH ROW
BEGIN
  DECLARE v_cond TINYINT UNSIGNED;
  SET v_cond = (SELECT f.codCondicionPago FROM factura f JOIN cliente cl ON cl.codCliente = f.codCliente WHERE f.numFactura = NEW.numFactura);
  SET NEW.codCliente = (SELECT f.codCliente FROM factura f JOIN cliente cl ON cl.codCliente = f.codCliente WHERE f.numFactura = NEW.numFactura);
  SET NEW.fecha_registro = (SELECT f.fechaFactura FROM factura f JOIN cliente cl ON cl.codCliente = f.codCliente WHERE f.numFactura = NEW.numFactura);
  SET NEW.monto_total = (SELECT f.monto_total FROM factura f JOIN cliente cl ON cl.codCliente = f.codCliente WHERE f.numFactura = NEW.numFactura);
  SET NEW.codPlazo = (SELECT IFNULL(NEW.codPlazo, cl.codPlazo) FROM factura f JOIN cliente cl ON cl.codCliente = f.codCliente WHERE f.numFactura = NEW.numFactura);
  IF v_cond <> 2 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cuenta por cobrar: solo las facturas a crédito generan cuenta por cobrar.';
  END IF;
  SET NEW.fecha_vencimiento = DATE_ADD(NEW.fecha_registro, INTERVAL (SELECT diasPlazo FROM plazo WHERE codPlazo = NEW.codPlazo) DAY);
  SET NEW.montoPendiente = NEW.monto_total;
  SET NEW.codEstadoCxC = IF(NEW.fecha_vencimiento < COALESCE(@fecha_corte, CURRENT_DATE), 2, 1);
END$$

CREATE TRIGGER trg_cxc_bu BEFORE UPDATE ON cuentas_por_cobrar FOR EACH ROW
BEGIN
  DECLARE v_estado_factura TINYINT UNSIGNED;
  IF NEW.numFactura <> OLD.numFactura THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cuenta por cobrar: no se cambia de factura.';
  END IF;
  SET NEW.codCliente = (SELECT codCliente FROM factura WHERE numFactura = NEW.numFactura);
  SET NEW.monto_total = (SELECT monto_total FROM factura WHERE numFactura = NEW.numFactura);
  SET v_estado_factura = (SELECT codEstadoFactura FROM factura WHERE numFactura = NEW.numFactura);
  SET NEW.fecha_vencimiento = DATE_ADD(NEW.fecha_registro, INTERVAL (SELECT diasPlazo FROM plazo WHERE codPlazo = NEW.codPlazo) DAY);
  IF v_estado_factura = 4 THEN
    SET NEW.montoPendiente = 0, NEW.codEstadoCxC = 4;
  ELSE
    SET NEW.montoPendiente = NEW.monto_total
        - (SELECT COALESCE(SUM(montoPagoCobro), 0) FROM cobro WHERE numeroCuentaPorCobrar = NEW.numeroCuentaPorCobrar);
    SET NEW.codEstadoCxC = CASE WHEN NEW.montoPendiente = 0 AND NEW.monto_total > 0 THEN 3
                                WHEN NEW.fecha_vencimiento < COALESCE(@fecha_corte, CURRENT_DATE) THEN 2
                                ELSE 1 END;
  END IF;
END$$
CREATE TRIGGER trg_cxc_bd BEFORE DELETE ON cuentas_por_cobrar FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cuenta por cobrar: no se elimina; se salda o se anula con su factura.';
END$$

CREATE PROCEDURE sp_validar_cobro(IN p_cxc INT UNSIGNED, IN p_monto DECIMAL(14,2), IN p_monto_anterior DECIMAL(14,2),
                                  IN p_fecha DATE, IN p_forma TINYINT UNSIGNED, IN p_banco TINYINT UNSIGNED, IN p_ref VARCHAR(30),
                                  IN p_empleado SMALLINT UNSIGNED)
BEGIN
  DECLARE v_pendiente DECIMAL(14,2);
  DECLARE v_registro DATE;
  DECLARE v_estado TINYINT UNSIGNED;
  SELECT montoPendiente, fecha_registro, codEstadoCxC INTO v_pendiente, v_registro, v_estado
    FROM cuentas_por_cobrar WHERE numeroCuentaPorCobrar = p_cxc;
  IF v_estado = 4 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cobro: la cuenta por cobrar está anulada.';
  ELSEIF p_monto > v_pendiente + p_monto_anterior THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cobro: el monto supera el saldo pendiente de la cuenta.';
  ELSEIF p_fecha < v_registro THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cobro: la fecha del cobro es anterior a la factura.';
  ELSEIF p_forma = 4 AND (p_banco IS NULL OR p_ref IS NULL) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cobro: un cobro con cheque requiere banco y referencia.';
  ELSEIF p_empleado IS NOT NULL AND NOT EXISTS (SELECT 1 FROM empleado WHERE codEmpleado = p_empleado AND estaActivo = 1) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cobro: el empleado que recibe no existe o está inactivo.';
  END IF;
END$$

CREATE TRIGGER trg_cobro_bi BEFORE INSERT ON cobro FOR EACH ROW
BEGIN
  IF NEW.fechaPagoCobro IS NULL THEN SET NEW.fechaPagoCobro = CURRENT_DATE; END IF;
  CALL sp_validar_cobro(NEW.numeroCuentaPorCobrar, NEW.montoPagoCobro, 0, NEW.fechaPagoCobro,
                        NEW.codFormaDePago, NEW.codBanco, NEW.referenciaCobro, NEW.codEmpleado);
END$$
CREATE TRIGGER trg_cobro_bu BEFORE UPDATE ON cobro FOR EACH ROW
BEGIN
  IF NEW.numeroCuentaPorCobrar <> OLD.numeroCuentaPorCobrar THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cobro: no se mueve a otra cuenta por cobrar.';
  END IF;
  CALL sp_validar_cobro(NEW.numeroCuentaPorCobrar, NEW.montoPagoCobro, OLD.montoPagoCobro, NEW.fechaPagoCobro,
                        NEW.codFormaDePago, NEW.codBanco, NEW.referenciaCobro, NEW.codEmpleado);
END$$
-- Un cobro recalcula la factura; ésta actualiza la CxC y el cliente.
CREATE TRIGGER trg_cobro_ai AFTER INSERT ON cobro FOR EACH ROW
BEGIN
  DECLARE v_factura INT UNSIGNED;
  SELECT numFactura INTO v_factura FROM cuentas_por_cobrar WHERE numeroCuentaPorCobrar = NEW.numeroCuentaPorCobrar;
  UPDATE factura SET subtotal = subtotal WHERE numFactura = v_factura;
  UPDATE formaDePago SET totalCobros = totalCobros WHERE codFormaDePago = NEW.codFormaDePago;
END$$
CREATE TRIGGER trg_cobro_au AFTER UPDATE ON cobro FOR EACH ROW
BEGIN
  DECLARE v_factura INT UNSIGNED;
  SELECT numFactura INTO v_factura FROM cuentas_por_cobrar WHERE numeroCuentaPorCobrar = NEW.numeroCuentaPorCobrar;
  UPDATE factura SET subtotal = subtotal WHERE numFactura = v_factura;
  UPDATE formaDePago SET totalCobros = totalCobros WHERE codFormaDePago IN (NEW.codFormaDePago, OLD.codFormaDePago);
END$$
CREATE TRIGGER trg_cobro_ad AFTER DELETE ON cobro FOR EACH ROW
BEGIN
  DECLARE v_factura INT UNSIGNED;
  SELECT numFactura INTO v_factura FROM cuentas_por_cobrar WHERE numeroCuentaPorCobrar = OLD.numeroCuentaPorCobrar;
  UPDATE factura SET subtotal = subtotal WHERE numFactura = v_factura;
  UPDATE formaDePago SET totalCobros = totalCobros WHERE codFormaDePago = OLD.codFormaDePago;
END$$

-- ------------------------------------------------------------
--  7. Productos, catálogos e inventario (RN15-RN17, S8, PDF 4.14)
-- ------------------------------------------------------------
-- La existencia del producto es la suma de sus almacenes; no se escribe a mano.
CREATE TRIGGER trg_producto_bi BEFORE INSERT ON producto FOR EACH ROW
  SET NEW.existencia = 0$$
CREATE TRIGGER trg_producto_bu BEFORE UPDATE ON producto FOR EACH ROW
  SET NEW.existencia = (SELECT COALESCE(SUM(existencia_actual), 0) FROM inventario_almacen WHERE codProducto = NEW.codProducto)$$
CREATE TRIGGER trg_producto_ai AFTER INSERT ON producto FOR EACH ROW
BEGIN
  UPDATE CategoriaProducto SET totalProductosCategoria = totalProductosCategoria WHERE codCategoriaProducto = NEW.codCategoriaProducto;
  UPDATE marca SET TotalProductosMarca = TotalProductosMarca WHERE codMarca = NEW.codMarca;
END$$
CREATE TRIGGER trg_producto_au AFTER UPDATE ON producto FOR EACH ROW
BEGIN
  IF NEW.codCategoriaProducto <> OLD.codCategoriaProducto THEN
    UPDATE CategoriaProducto SET totalProductosCategoria = totalProductosCategoria
     WHERE codCategoriaProducto IN (NEW.codCategoriaProducto, OLD.codCategoriaProducto);
  END IF;
  IF NEW.codMarca <> OLD.codMarca THEN
    UPDATE marca SET TotalProductosMarca = TotalProductosMarca WHERE codMarca IN (NEW.codMarca, OLD.codMarca);
  END IF;
END$$
CREATE TRIGGER trg_producto_ad AFTER DELETE ON producto FOR EACH ROW
BEGIN
  UPDATE CategoriaProducto SET totalProductosCategoria = totalProductosCategoria WHERE codCategoriaProducto = OLD.codCategoriaProducto;
  UPDATE marca SET TotalProductosMarca = TotalProductosMarca WHERE codMarca = OLD.codMarca;
END$$

CREATE TRIGGER trg_categoriaproducto_bi BEFORE INSERT ON CategoriaProducto FOR EACH ROW
  SET NEW.totalProductosCategoria = 0$$
CREATE TRIGGER trg_categoriaproducto_bu BEFORE UPDATE ON CategoriaProducto FOR EACH ROW
  SET NEW.totalProductosCategoria = (SELECT COUNT(*) FROM producto WHERE codCategoriaProducto = NEW.codCategoriaProducto)$$
CREATE TRIGGER trg_marca_bi BEFORE INSERT ON marca FOR EACH ROW
  SET NEW.TotalProductosMarca = 0$$
CREATE TRIGGER trg_marca_bu BEFORE UPDATE ON marca FOR EACH ROW
  SET NEW.TotalProductosMarca = (SELECT COUNT(*) FROM producto WHERE codMarca = NEW.codMarca)$$

CREATE TRIGGER trg_inventario_almacen_ai AFTER INSERT ON inventario_almacen FOR EACH ROW
  UPDATE producto SET existencia = existencia WHERE codProducto = NEW.codProducto$$
CREATE TRIGGER trg_inventario_almacen_au AFTER UPDATE ON inventario_almacen FOR EACH ROW
  UPDATE producto SET existencia = existencia WHERE codProducto IN (NEW.codProducto, OLD.codProducto)$$
CREATE TRIGGER trg_inventario_almacen_ad AFTER DELETE ON inventario_almacen FOR EACH ROW
  UPDATE producto SET existencia = existencia WHERE codProducto = OLD.codProducto$$

-- Cada línea de un movimiento suma o resta existencia en su almacén según el signo del tipo de movimiento.
CREATE PROCEDURE sp_aplicar_movimiento(IN p_mov INT UNSIGNED, IN p_producto INT UNSIGNED, IN p_marca SMALLINT UNSIGNED,
                                       IN p_cantidad DECIMAL(10,2), IN p_sentido TINYINT)
BEGIN
  DECLARE v_almacen TINYINT UNSIGNED;
  DECLARE v_delta DECIMAL(10,2);
  DECLARE v_actual DECIMAL(10,2) DEFAULT 0;
  SELECT m.codAlmacen, p_cantidad * t.signo * p_sentido INTO v_almacen, v_delta
    FROM movimiento_inventario m JOIN tipoMovimiento t ON t.codTipoMovimiento = m.codTipoMovimiento
   WHERE m.codMovimiento = p_mov;
  SELECT COALESCE(MAX(existencia_actual), 0) INTO v_actual FROM inventario_almacen
   WHERE codAlmacen = v_almacen AND codProducto = p_producto AND codMarca = p_marca;
  IF v_actual + v_delta < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Inventario: existencia insuficiente en el almacén para esta salida.';
  END IF;
  IF EXISTS (SELECT 1 FROM inventario_almacen WHERE codAlmacen = v_almacen AND codProducto = p_producto AND codMarca = p_marca) THEN
    UPDATE inventario_almacen SET existencia_actual = existencia_actual + v_delta
     WHERE codAlmacen = v_almacen AND codProducto = p_producto AND codMarca = p_marca;
  ELSE
    INSERT INTO inventario_almacen (codAlmacen, codProducto, codMarca, existencia_actual)
    VALUES (v_almacen, p_producto, p_marca, v_delta);
  END IF;
END$$

CREATE TRIGGER trg_detalle_movimiento_bi BEFORE INSERT ON detalle_movimiento FOR EACH ROW
BEGIN
  IF NEW.codMarca IS NULL THEN
    SET NEW.codMarca = (SELECT codMarca FROM producto WHERE codProducto = NEW.codProducto);
  END IF;
END$$
CREATE TRIGGER trg_detalle_movimiento_ai AFTER INSERT ON detalle_movimiento FOR EACH ROW
  CALL sp_aplicar_movimiento(NEW.codMovimiento, NEW.codProducto, NEW.codMarca, NEW.cantidad, 1)$$
CREATE TRIGGER trg_detalle_movimiento_au AFTER UPDATE ON detalle_movimiento FOR EACH ROW
BEGIN
  CALL sp_aplicar_movimiento(OLD.codMovimiento, OLD.codProducto, OLD.codMarca, OLD.cantidad, -1);
  CALL sp_aplicar_movimiento(NEW.codMovimiento, NEW.codProducto, NEW.codMarca, NEW.cantidad, 1);
END$$
CREATE TRIGGER trg_detalle_movimiento_ad AFTER DELETE ON detalle_movimiento FOR EACH ROW
  CALL sp_aplicar_movimiento(OLD.codMovimiento, OLD.codProducto, OLD.codMarca, OLD.cantidad, -1)$$
-- El tipo o el almacén de un movimiento con líneas no se cambia (descuadraría la existencia).
CREATE TRIGGER trg_movimiento_inventario_bu BEFORE UPDATE ON movimiento_inventario FOR EACH ROW
BEGIN
  IF (NEW.codTipoMovimiento <> OLD.codTipoMovimiento OR NEW.codAlmacen <> OLD.codAlmacen)
     AND EXISTS (SELECT 1 FROM detalle_movimiento WHERE codMovimiento = OLD.codMovimiento) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Movimiento: no se cambia el tipo ni el almacén de un movimiento con productos.';
  END IF;
END$$

-- ------------------------------------------------------------
--  8. Compras (RN17-RN19, S6)
-- ------------------------------------------------------------
CREATE TRIGGER trg_compra_bi BEFORE INSERT ON compra FOR EACH ROW
  SET NEW.totalCompra = 0$$
CREATE TRIGGER trg_compra_bu BEFORE UPDATE ON compra FOR EACH ROW
BEGIN
  IF NEW.codSuplidor <> OLD.codSuplidor AND EXISTS (SELECT 1 FROM detalle_compra WHERE numeroCompra = OLD.numeroCompra) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Compra: no se cambia el suplidor de una compra con productos.';
  END IF;
  SET NEW.totalCompra = (SELECT COALESCE(SUM(importe), 0) FROM detalle_compra WHERE numeroCompra = NEW.numeroCompra);
END$$
CREATE TRIGGER trg_compra_au AFTER UPDATE ON compra FOR EACH ROW
  UPDATE factura_compra SET totalCompra = totalCompra WHERE numeroCompra = NEW.numeroCompra$$

CREATE TRIGGER trg_detalle_compra_bi BEFORE INSERT ON detalle_compra FOR EACH ROW
BEGIN
  DECLARE v_suplidor SMALLINT UNSIGNED;
  DECLARE v_precio DECIMAL(10,2);
  DECLARE v_estado TINYINT UNSIGNED;
  SELECT codSuplidor, codEstadoCompra INTO v_suplidor, v_estado FROM compra WHERE numeroCompra = NEW.numeroCompra;
  IF v_estado = 4 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Compra: una compra anulada no se modifica.';
  END IF;
  -- RN17: el suplidor de la compra debe suministrar ese producto.
  SELECT MAX(precioCompra) INTO v_precio FROM Inventario_Suplidor WHERE codSuplidor = v_suplidor AND codProducto = NEW.codProducto;
  IF v_precio IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Compra: el suplidor no suministra ese producto (regístrelo en Inventario_Suplidor).';
  END IF;
  IF NEW.precioCompra IS NULL THEN SET NEW.precioCompra = v_precio; END IF;
  SET NEW.importe = ROUND(NEW.cantidad * NEW.precioCompra, 2);
END$$
CREATE TRIGGER trg_detalle_compra_bu BEFORE UPDATE ON detalle_compra FOR EACH ROW
BEGIN
  IF NEW.numeroCompra <> OLD.numeroCompra OR NEW.codProducto <> OLD.codProducto THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Compra: para cambiar el producto elimine la línea y cree otra.';
  END IF;
  IF (SELECT codEstadoCompra FROM compra WHERE numeroCompra = NEW.numeroCompra) = 4 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Compra: una compra anulada no se modifica.';
  END IF;
  SET NEW.importe = ROUND(NEW.cantidad * NEW.precioCompra, 2);
END$$

-- El precio del suplidor queda como el costo de su compra más reciente (último costo, P21).
CREATE PROCEDURE sp_actualizar_ultimo_costo(IN p_compra INT UNSIGNED, IN p_producto INT UNSIGNED)
BEGIN
  DECLARE v_suplidor SMALLINT UNSIGNED;
  DECLARE v_costo DECIMAL(10,2);
  SELECT codSuplidor INTO v_suplidor FROM compra WHERE numeroCompra = p_compra;
  SELECT d.precioCompra INTO v_costo
    FROM detalle_compra d JOIN compra c ON c.numeroCompra = d.numeroCompra
   WHERE c.codSuplidor = v_suplidor AND d.codProducto = p_producto AND c.codEstadoCompra <> 4
   ORDER BY c.fechaCompra DESC, c.numeroCompra DESC LIMIT 1;
  IF v_costo IS NOT NULL THEN
    UPDATE Inventario_Suplidor SET precioCompra = v_costo WHERE codSuplidor = v_suplidor AND codProducto = p_producto;
  END IF;
END$$
CREATE TRIGGER trg_detalle_compra_ai AFTER INSERT ON detalle_compra FOR EACH ROW
BEGIN
  UPDATE compra SET totalCompra = totalCompra WHERE numeroCompra = NEW.numeroCompra;
  CALL sp_actualizar_ultimo_costo(NEW.numeroCompra, NEW.codProducto);
END$$
CREATE TRIGGER trg_detalle_compra_au AFTER UPDATE ON detalle_compra FOR EACH ROW
BEGIN
  UPDATE compra SET totalCompra = totalCompra WHERE numeroCompra = NEW.numeroCompra;
  CALL sp_actualizar_ultimo_costo(NEW.numeroCompra, NEW.codProducto);
END$$
CREATE TRIGGER trg_detalle_compra_ad AFTER DELETE ON detalle_compra FOR EACH ROW
BEGIN
  UPDATE compra SET totalCompra = totalCompra WHERE numeroCompra = OLD.numeroCompra;
  CALL sp_actualizar_ultimo_costo(OLD.numeroCompra, OLD.codProducto);
END$$

-- ------------------------------------------------------------
--  9. Facturas de compra y cuentas por pagar (S5, PDF 4.12)
-- ------------------------------------------------------------
CREATE TRIGGER trg_factura_compra_bi BEFORE INSERT ON factura_compra FOR EACH ROW
BEGIN
  SET NEW.codSuplidor = (SELECT codSuplidor FROM compra WHERE numeroCompra = NEW.numeroCompra);
  SET NEW.totalCompra = (SELECT totalCompra FROM compra WHERE numeroCompra = NEW.numeroCompra);
  IF NEW.codEstadoCompra = 3 THEN SET NEW.codEstadoCompra = 1; END IF;
  SET NEW.totalImpuestos = 0, NEW.totalFacturaCompra = NEW.totalCompra;
END$$
CREATE TRIGGER trg_factura_compra_bu BEFORE UPDATE ON factura_compra FOR EACH ROW
BEGIN
  DECLARE v_pagado DECIMAL(14,2);
  IF NEW.numeroCompra <> OLD.numeroCompra OR NEW.codCondicionPago <> OLD.codCondicionPago THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura de compra: la compra y la condición de pago no se modifican.';
  END IF;
  SET NEW.codSuplidor = (SELECT codSuplidor FROM compra WHERE numeroCompra = NEW.numeroCompra);
  SET NEW.totalCompra = (SELECT totalCompra FROM compra WHERE numeroCompra = NEW.numeroCompra);
  SET NEW.totalImpuestos = ROUND(NEW.totalCompra *
        (SELECT COALESCE(SUM(i.valorImpuesto), 0) FROM Impuestos_Aplicados ia JOIN Impuesto i ON i.codImpuesto = ia.codImpuesto
          WHERE ia.numFacturaCompra = NEW.numFacturaCompra) / 100, 2);
  SET NEW.totalFacturaCompra = NEW.totalCompra + NEW.totalImpuestos;
  SET v_pagado = (SELECT COALESCE(SUM(montoTotalPagoFC), 0) FROM pagoFC WHERE numFacturaCompra = NEW.numFacturaCompra)
               + (SELECT COALESCE(SUM(p.montoPagoCxP), 0) FROM PagoCxP p
                    JOIN cuentas_por_pagar c ON c.numeroCuentaPorPagar = p.numeroCuentaPorPagar
                   WHERE c.numFacturaCompra = NEW.numFacturaCompra);
  IF OLD.codEstadoCompra = 4 AND NEW.codEstadoCompra <> 4 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura de compra: una factura anulada no se reactiva.';
  ELSEIF NEW.codEstadoCompra = 4 AND OLD.codEstadoCompra <> 4 AND v_pagado > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura de compra: no se puede anular con pagos registrados.';
  ELSEIF NEW.codEstadoCompra <> 4 THEN
    IF v_pagado > NEW.totalFacturaCompra THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura de compra: lo pagado supera el total.';
    END IF;
    IF NEW.totalFacturaCompra > 0 AND v_pagado >= NEW.totalFacturaCompra THEN
      SET NEW.codEstadoCompra = 3;
    ELSEIF NEW.codEstadoCompra = 3 THEN
      SET NEW.codEstadoCompra = 2;
    END IF;
  END IF;
END$$
CREATE TRIGGER trg_factura_compra_au AFTER UPDATE ON factura_compra FOR EACH ROW
  UPDATE cuentas_por_pagar SET totalFacturaCompra = totalFacturaCompra WHERE numFacturaCompra = NEW.numFacturaCompra$$

CREATE TRIGGER trg_impuestos_aplicados_ai AFTER INSERT ON Impuestos_Aplicados FOR EACH ROW
  UPDATE factura_compra SET totalCompra = totalCompra WHERE numFacturaCompra = NEW.numFacturaCompra$$
CREATE TRIGGER trg_impuestos_aplicados_ad AFTER DELETE ON Impuestos_Aplicados FOR EACH ROW
  UPDATE factura_compra SET totalCompra = totalCompra WHERE numFacturaCompra = OLD.numFacturaCompra$$
CREATE TRIGGER trg_impuestos_aplicados_au AFTER UPDATE ON Impuestos_Aplicados FOR EACH ROW
  UPDATE factura_compra SET totalCompra = totalCompra WHERE numFacturaCompra IN (NEW.numFacturaCompra, OLD.numFacturaCompra)$$

CREATE TRIGGER trg_cxp_bi BEFORE INSERT ON cuentas_por_pagar FOR EACH ROW
BEGIN
  DECLARE v_cond, v_estado TINYINT UNSIGNED;
  SET v_cond = (SELECT codCondicionPago FROM factura_compra WHERE numFacturaCompra = NEW.numFacturaCompra);
  SET v_estado = (SELECT codEstadoCompra FROM factura_compra WHERE numFacturaCompra = NEW.numFacturaCompra);
  SET NEW.totalFacturaCompra = (SELECT totalFacturaCompra FROM factura_compra WHERE numFacturaCompra = NEW.numFacturaCompra);
  SET NEW.fecha_registro = (SELECT IFNULL(NEW.fecha_registro, fechaFacturaCompra) FROM factura_compra WHERE numFacturaCompra = NEW.numFacturaCompra);
  IF v_cond <> 2 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cuenta por pagar: solo las facturas de compra a crédito generan cuenta por pagar.';
  ELSEIF v_estado = 4 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cuenta por pagar: la factura de compra está anulada.';
  ELSEIF NEW.fecha_vencimiento < NEW.fecha_registro THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cuenta por pagar: el vencimiento es anterior al registro.';
  END IF;
  SET NEW.montoPendiente = NEW.totalFacturaCompra;
  SET NEW.codEstadoCxP = IF(NEW.fecha_vencimiento < COALESCE(@fecha_corte, CURRENT_DATE), 2, 1);
END$$
CREATE TRIGGER trg_cxp_bu BEFORE UPDATE ON cuentas_por_pagar FOR EACH ROW
BEGIN
  DECLARE v_estado TINYINT UNSIGNED;
  IF NEW.numFacturaCompra <> OLD.numFacturaCompra THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cuenta por pagar: no se cambia de factura de compra.';
  END IF;
  SET NEW.totalFacturaCompra = (SELECT totalFacturaCompra FROM factura_compra WHERE numFacturaCompra = NEW.numFacturaCompra);
  SET v_estado = (SELECT codEstadoCompra FROM factura_compra WHERE numFacturaCompra = NEW.numFacturaCompra);
  IF v_estado = 4 THEN
    SET NEW.montoPendiente = 0, NEW.codEstadoCxP = 4;
  ELSE
    SET NEW.montoPendiente = NEW.totalFacturaCompra
        - (SELECT COALESCE(SUM(montoPagoCxP), 0) FROM PagoCxP WHERE numeroCuentaPorPagar = NEW.numeroCuentaPorPagar);
    SET NEW.codEstadoCxP = CASE WHEN NEW.montoPendiente = 0 AND NEW.totalFacturaCompra > 0 THEN 3
                                WHEN NEW.fecha_vencimiento < COALESCE(@fecha_corte, CURRENT_DATE) THEN 2
                                ELSE 1 END;
  END IF;
END$$

CREATE TRIGGER trg_pagofc_bi BEFORE INSERT ON pagoFC FOR EACH ROW
BEGIN
  DECLARE v_cond, v_estado TINYINT UNSIGNED;
  DECLARE v_total DECIMAL(14,2);
  SELECT codCondicionPago, codEstadoCompra, totalFacturaCompra INTO v_cond, v_estado, v_total
    FROM factura_compra WHERE numFacturaCompra = NEW.numFacturaCompra;
  IF v_cond = 2 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pago de compra: las facturas de compra a crédito se pagan por su cuenta por pagar.';
  ELSEIF v_estado = 4 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pago de compra: la factura de compra está anulada.';
  ELSEIF NEW.montoTotalPagoFC + (SELECT COALESCE(SUM(montoTotalPagoFC), 0) FROM pagoFC WHERE numFacturaCompra = NEW.numFacturaCompra) > v_total THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pago de compra: el monto supera lo pendiente de la factura.';
  END IF;
END$$
CREATE TRIGGER trg_pagofc_ai AFTER INSERT ON pagoFC FOR EACH ROW
BEGIN
  UPDATE factura_compra SET totalCompra = totalCompra WHERE numFacturaCompra = NEW.numFacturaCompra;
  UPDATE formaDePago SET totalPagoFC = totalPagoFC WHERE codFormaDePago = NEW.codFormaDePago;
END$$
CREATE TRIGGER trg_pagofc_au AFTER UPDATE ON pagoFC FOR EACH ROW
BEGIN
  UPDATE factura_compra SET totalCompra = totalCompra WHERE numFacturaCompra IN (NEW.numFacturaCompra, OLD.numFacturaCompra);
  UPDATE formaDePago SET totalPagoFC = totalPagoFC WHERE codFormaDePago IN (NEW.codFormaDePago, OLD.codFormaDePago);
END$$
CREATE TRIGGER trg_pagofc_ad AFTER DELETE ON pagoFC FOR EACH ROW
BEGIN
  UPDATE factura_compra SET totalCompra = totalCompra WHERE numFacturaCompra = OLD.numFacturaCompra;
  UPDATE formaDePago SET totalPagoFC = totalPagoFC WHERE codFormaDePago = OLD.codFormaDePago;
END$$

CREATE TRIGGER trg_pagocxp_bi BEFORE INSERT ON PagoCxP FOR EACH ROW
BEGIN
  DECLARE v_pendiente DECIMAL(14,2);
  DECLARE v_estado TINYINT UNSIGNED;
  SELECT montoPendiente, codEstadoCxP INTO v_pendiente, v_estado FROM cuentas_por_pagar WHERE numeroCuentaPorPagar = NEW.numeroCuentaPorPagar;
  IF v_estado = 4 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pago CxP: la cuenta por pagar está anulada.';
  ELSEIF NEW.montoPagoCxP > v_pendiente THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pago CxP: el monto supera el saldo pendiente.';
  ELSEIF NEW.codFormaDePago = 4 AND (NEW.codBanco IS NULL OR NEW.referenciaPagoCxP IS NULL) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pago CxP: un pago con cheque requiere banco y referencia.';
  END IF;
END$$
CREATE TRIGGER trg_pagocxp_bu BEFORE UPDATE ON PagoCxP FOR EACH ROW
BEGIN
  IF NEW.numeroCuentaPorPagar <> OLD.numeroCuentaPorPagar THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pago CxP: no se mueve a otra cuenta por pagar.';
  ELSEIF NEW.montoPagoCxP > OLD.montoPagoCxP + (SELECT montoPendiente FROM cuentas_por_pagar WHERE numeroCuentaPorPagar = NEW.numeroCuentaPorPagar) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pago CxP: el monto supera el saldo pendiente.';
  END IF;
END$$
CREATE TRIGGER trg_pagocxp_ai AFTER INSERT ON PagoCxP FOR EACH ROW
BEGIN
  DECLARE v_fc INT UNSIGNED;
  SELECT numFacturaCompra INTO v_fc FROM cuentas_por_pagar WHERE numeroCuentaPorPagar = NEW.numeroCuentaPorPagar;
  UPDATE factura_compra SET totalCompra = totalCompra WHERE numFacturaCompra = v_fc;
  UPDATE formaDePago SET totalPagoCxP = totalPagoCxP WHERE codFormaDePago = NEW.codFormaDePago;
END$$
CREATE TRIGGER trg_pagocxp_au AFTER UPDATE ON PagoCxP FOR EACH ROW
BEGIN
  DECLARE v_fc INT UNSIGNED;
  SELECT numFacturaCompra INTO v_fc FROM cuentas_por_pagar WHERE numeroCuentaPorPagar = NEW.numeroCuentaPorPagar;
  UPDATE factura_compra SET totalCompra = totalCompra WHERE numFacturaCompra = v_fc;
  UPDATE formaDePago SET totalPagoCxP = totalPagoCxP WHERE codFormaDePago IN (NEW.codFormaDePago, OLD.codFormaDePago);
END$$
CREATE TRIGGER trg_pagocxp_ad AFTER DELETE ON PagoCxP FOR EACH ROW
BEGIN
  DECLARE v_fc INT UNSIGNED;
  SELECT numFacturaCompra INTO v_fc FROM cuentas_por_pagar WHERE numeroCuentaPorPagar = OLD.numeroCuentaPorPagar;
  UPDATE factura_compra SET totalCompra = totalCompra WHERE numFacturaCompra = v_fc;
  UPDATE formaDePago SET totalPagoCxP = totalPagoCxP WHERE codFormaDePago = OLD.codFormaDePago;
END$$

-- ------------------------------------------------------------
--  10. Nómina y bonos (PDF 4.8)
-- ------------------------------------------------------------
CREATE PROCEDURE sp_validar_nomina_abierta(IN p_nomina SMALLINT UNSIGNED)
BEGIN
  IF (SELECT codEstado_nomina FROM nomina WHERE codNomina = p_nomina) = 2 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Nómina: la nómina está cerrada y no se modifica.';
  END IF;
END$$

CREATE TRIGGER trg_nomina_bi BEFORE INSERT ON nomina FOR EACH ROW
  SET NEW.subtotalNomina = 0, NEW.montoTotalNomina = 0, NEW.totalDeduccionPorcentaje = 0$$
CREATE TRIGGER trg_nomina_bu BEFORE UPDATE ON nomina FOR EACH ROW
BEGIN
  IF OLD.codEstado_nomina = 2 AND NEW.codEstado_nomina <> 2 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Nómina: una nómina cerrada no se reabre.';
  END IF;
  IF NEW.codEstado_nomina = 2 AND NEW.fechaPagadaNomina IS NULL THEN
    SET NEW.fechaPagadaNomina = CURRENT_DATE;
  END IF;
  SET NEW.totalDeduccionPorcentaje = (SELECT COALESCE(SUM(valorDeduccion), 0) FROM deduccion_nomina WHERE codNomina = NEW.codNomina);
  SET NEW.subtotalNomina   = (SELECT COALESCE(SUM(salarioBruto), 0) FROM detalle_nomina WHERE codNomina = NEW.codNomina);
  SET NEW.montoTotalNomina = (SELECT COALESCE(SUM(salarioNeto), 0)  FROM detalle_nomina WHERE codNomina = NEW.codNomina);
END$$

-- El salario y el cargo se toman del empleado; deducido = bruto x % de deducciones de la nómina.
CREATE TRIGGER trg_detalle_nomina_bi BEFORE INSERT ON detalle_nomina FOR EACH ROW
BEGIN
  CALL sp_validar_nomina_abierta(NEW.codNomina);
  IF NOT EXISTS (SELECT 1 FROM empleado WHERE codEmpleado = NEW.codEmpleado AND estaActivo = 1) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Nómina: el empleado no existe o está inactivo.';
  END IF;
  IF NEW.codCargo IS NULL THEN
    SET NEW.codCargo = (SELECT codCargo FROM empleado WHERE codEmpleado = NEW.codEmpleado);
  END IF;
  IF NEW.salarioBruto IS NULL THEN
    SET NEW.salarioBruto = (SELECT salarioBruto FROM cargo WHERE codCargo = NEW.codCargo);
  END IF;
  SET NEW.totalIngresosDeducidos = ROUND(NEW.salarioBruto *
        (SELECT COALESCE(SUM(valorDeduccion), 0) FROM deduccion_nomina WHERE codNomina = NEW.codNomina) / 100, 2);
  SET NEW.salarioNeto = NEW.salarioBruto - NEW.totalIngresosDeducidos;
END$$
CREATE TRIGGER trg_detalle_nomina_bu BEFORE UPDATE ON detalle_nomina FOR EACH ROW
BEGIN
  CALL sp_validar_nomina_abierta(OLD.codNomina);
  SET NEW.totalIngresosDeducidos = ROUND(NEW.salarioBruto *
        (SELECT COALESCE(SUM(valorDeduccion), 0) FROM deduccion_nomina WHERE codNomina = NEW.codNomina) / 100, 2);
  SET NEW.salarioNeto = NEW.salarioBruto - NEW.totalIngresosDeducidos;
END$$
CREATE TRIGGER trg_detalle_nomina_bd BEFORE DELETE ON detalle_nomina FOR EACH ROW
  CALL sp_validar_nomina_abierta(OLD.codNomina)$$
CREATE TRIGGER trg_detalle_nomina_ai AFTER INSERT ON detalle_nomina FOR EACH ROW
  UPDATE nomina SET subtotalNomina = subtotalNomina WHERE codNomina = NEW.codNomina$$
CREATE TRIGGER trg_detalle_nomina_au AFTER UPDATE ON detalle_nomina FOR EACH ROW
  UPDATE nomina SET subtotalNomina = subtotalNomina WHERE codNomina IN (NEW.codNomina, OLD.codNomina)$$
CREATE TRIGGER trg_detalle_nomina_ad AFTER DELETE ON detalle_nomina FOR EACH ROW
  UPDATE nomina SET subtotalNomina = subtotalNomina WHERE codNomina = OLD.codNomina$$

-- La deducción se copia del catálogo (valor histórico) y recalcula a todos los empleados de la nómina.
CREATE TRIGGER trg_deduccion_nomina_bi BEFORE INSERT ON deduccion_nomina FOR EACH ROW
BEGIN
  CALL sp_validar_nomina_abierta(NEW.codNomina);
  IF NEW.valorDeduccion IS NULL THEN
    SET NEW.valorDeduccion = (SELECT valorDeduccion FROM deduccion WHERE codDeduccion = NEW.codDeduccion);
  END IF;
END$$
CREATE TRIGGER trg_deduccion_nomina_bu BEFORE UPDATE ON deduccion_nomina FOR EACH ROW
  CALL sp_validar_nomina_abierta(OLD.codNomina)$$
CREATE TRIGGER trg_deduccion_nomina_bd BEFORE DELETE ON deduccion_nomina FOR EACH ROW
  CALL sp_validar_nomina_abierta(OLD.codNomina)$$
CREATE TRIGGER trg_deduccion_nomina_ai AFTER INSERT ON deduccion_nomina FOR EACH ROW
BEGIN
  UPDATE detalle_nomina SET salarioBruto = salarioBruto WHERE codNomina = NEW.codNomina;
  UPDATE nomina SET subtotalNomina = subtotalNomina WHERE codNomina = NEW.codNomina;
END$$
CREATE TRIGGER trg_deduccion_nomina_au AFTER UPDATE ON deduccion_nomina FOR EACH ROW
BEGIN
  UPDATE detalle_nomina SET salarioBruto = salarioBruto WHERE codNomina IN (NEW.codNomina, OLD.codNomina);
  UPDATE nomina SET subtotalNomina = subtotalNomina WHERE codNomina IN (NEW.codNomina, OLD.codNomina);
END$$
CREATE TRIGGER trg_deduccion_nomina_ad AFTER DELETE ON deduccion_nomina FOR EACH ROW
BEGIN
  UPDATE detalle_nomina SET salarioBruto = salarioBruto WHERE codNomina = OLD.codNomina;
  UPDATE nomina SET subtotalNomina = subtotalNomina WHERE codNomina = OLD.codNomina;
END$$

CREATE TRIGGER trg_empleado_bono_bi BEFORE INSERT ON empleado_bono FOR EACH ROW
BEGIN
  IF NEW.valorBono IS NULL THEN
    SET NEW.valorBono = (SELECT valorBono FROM Bono WHERE codBono = NEW.codBono);
  END IF;
END$$

-- ------------------------------------------------------------
--  11. Estados que dependen de la fecha (vencimientos)
-- ------------------------------------------------------------
-- Recalcula Vigente/Vencida de CxC y CxP, y marca como Vencidos los NCF disponibles de rangos expirados.
-- Ejemplo: CALL sp_actualizar_estados(CURRENT_DATE);  o a una fecha de corte: CALL sp_actualizar_estados('2026-09-23');
CREATE PROCEDURE sp_actualizar_estados(IN p_fecha DATE)
BEGIN
  SET @fecha_corte = p_fecha;
  UPDATE cuentas_por_cobrar SET codPlazo = codPlazo;
  UPDATE cuentas_por_pagar SET totalFacturaCompra = totalFacturaCompra;
  UPDATE ComprobanteFiscal c JOIN RangoComprobante r ON r.codRangoComprobante = c.codRangoComprobante
     SET c.codEstadoNCF = 4
   WHERE c.codEstadoNCF = 1 AND r.fechaValidez IS NOT NULL AND r.fechaValidez < p_fecha;
  SET @fecha_corte = NULL;
END$$

DELIMITER ;
