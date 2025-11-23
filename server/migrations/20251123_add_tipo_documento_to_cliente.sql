-- Agrega el campo tipo_documento a la tabla Cliente para soportar el formulario actualizado
ALTER TABLE Cliente
  ADD COLUMN tipo_documento ENUM('CC', 'TI', 'PP', 'CE', 'NIT') NOT NULL DEFAULT 'CC'
    AFTER documento;

-- Valores existentes reciben el default 'CC'; actualice manualmente si necesita otro valor.
