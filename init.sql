DROP TABLE IF EXISTS "ProductRating" CASCADE;
DROP TABLE IF EXISTS "ProductComment" CASCADE;
DROP TABLE IF EXISTS "TransferProof" CASCADE;
DROP TABLE IF EXISTS "PaymentRecord" CASCADE;
DROP TABLE IF EXISTS "OrderItem" CASCADE;
DROP TABLE IF EXISTS "Order" CASCADE;
DROP TABLE IF EXISTS "CartItem" CASCADE;
DROP TABLE IF EXISTS "ShippingZone" CASCADE;
DROP TABLE IF EXISTS "Product" CASCADE;
DROP TABLE IF EXISTS "Category" CASCADE;
DROP TABLE IF EXISTS "Address" CASCADE;
DROP TABLE IF EXISTS "User" CASCADE;
DROP TABLE IF EXISTS "CompanyBankAccount" CASCADE;
DROP TYPE IF EXISTS "PaymentRecordStatus" CASCADE;
DROP TYPE IF EXISTS "PaymentMethod" CASCADE;
DROP TYPE IF EXISTS "OrderStatus" CASCADE;

CREATE TYPE "OrderStatus" AS ENUM ('PENDING_PAYMENT', 'PAID', 'PROCESSING', 'SHIPPED', 'DELIVERED', 'CANCELLED');
CREATE TYPE "PaymentMethod" AS ENUM ('CASH_ON_DELIVERY', 'BANK_TRANSFER');
CREATE TYPE "PaymentRecordStatus" AS ENUM ('PENDING', 'COMPLETED', 'FAILED');

CREATE TABLE "User" (
    "id" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "password" TEXT NOT NULL,
    "fullName" TEXT NOT NULL,
    "role" TEXT NOT NULL DEFAULT 'CUSTOMER',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "Address" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "label" TEXT,
    "line1" TEXT NOT NULL,
    "line2" TEXT,
    "department" TEXT NOT NULL,
    "municipality" TEXT NOT NULL,
    "colony" TEXT NOT NULL,
    "phone" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "Address_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "Category" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "description" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "Category_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "Product" (
    "id" TEXT NOT NULL,
    "categoryId" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "price" DECIMAL(12,2) NOT NULL,
    "stock" INTEGER NOT NULL DEFAULT 0,
    "imageUrl" TEXT,
    "sku" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "Product_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "CartItem" (
    "id" TEXT NOT NULL,
    "userId" TEXT,
    "guestSessionId" TEXT,
    "productId" TEXT NOT NULL,
    "quantity" INTEGER NOT NULL DEFAULT 1,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "CartItem_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "ShippingZone" (
    "id" TEXT NOT NULL,
    "zone" TEXT NOT NULL,
    "department" TEXT NOT NULL,
    "municipality" TEXT NOT NULL,
    "colony" TEXT NOT NULL,
    "price" DECIMAL(12,2) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "ShippingZone_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "Order" (
    "id" TEXT NOT NULL,
    "orderNumber" TEXT NOT NULL,
    "userId" TEXT,
    "status" "OrderStatus" NOT NULL DEFAULT 'PENDING_PAYMENT',
    "paymentMethod" "PaymentMethod" NOT NULL,
    "recipientName" TEXT NOT NULL,
    "recipientPhone" TEXT NOT NULL,
    "line1" TEXT NOT NULL,
    "line2" TEXT,
    "department" TEXT NOT NULL,
    "municipality" TEXT NOT NULL,
    "colony" TEXT NOT NULL,
    "shippingPrice" DECIMAL(12,2) NOT NULL,
    "subtotal" DECIMAL(12,2) NOT NULL,
    "total" DECIMAL(12,2) NOT NULL,
    "paymentExpiresAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "Order_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "OrderItem" (
    "id" TEXT NOT NULL,
    "orderId" TEXT NOT NULL,
    "productId" TEXT NOT NULL,
    "quantity" INTEGER NOT NULL,
    "unitPrice" DECIMAL(12,2) NOT NULL,
    CONSTRAINT "OrderItem_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "PaymentRecord" (
    "id" TEXT NOT NULL,
    "orderId" TEXT NOT NULL,
    "method" "PaymentMethod" NOT NULL,
    "status" "PaymentRecordStatus" NOT NULL DEFAULT 'PENDING',
    "amount" DECIMAL(12,2) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "PaymentRecord_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "TransferProof" (
    "id" TEXT NOT NULL,
    "orderId" TEXT NOT NULL,
    "userId" TEXT,
    "filePath" TEXT NOT NULL,
    "uploadedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "TransferProof_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "ProductComment" (
    "id" TEXT NOT NULL,
    "productId" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "ProductComment_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "ProductRating" (
    "id" TEXT NOT NULL,
    "productId" TEXT NOT NULL,
    "score" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "ProductRating_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "CompanyBankAccount" (
    "id" TEXT NOT NULL,
    "bankName" TEXT NOT NULL,
    "accountHolder" TEXT NOT NULL,
    "accountNumber" TEXT NOT NULL,
    "accountType" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "displayOrder" INTEGER NOT NULL DEFAULT 0,
    CONSTRAINT "CompanyBankAccount_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "User_email_key" ON "User"("email");
CREATE UNIQUE INDEX "Category_slug_key" ON "Category"("slug");
CREATE UNIQUE INDEX "Product_sku_key" ON "Product"("sku");
CREATE INDEX "CartItem_guestSessionId_idx" ON "CartItem"("guestSessionId");
CREATE UNIQUE INDEX "CartItem_userId_productId_key" ON "CartItem"("userId", "productId");
CREATE UNIQUE INDEX "CartItem_guestSessionId_productId_key" ON "CartItem"("guestSessionId", "productId");
CREATE INDEX "ShippingZone_department_municipality_colony_idx" ON "ShippingZone"("department", "municipality", "colony");
CREATE UNIQUE INDEX "Order_orderNumber_key" ON "Order"("orderNumber");
CREATE UNIQUE INDEX "TransferProof_orderId_key" ON "TransferProof"("orderId");

ALTER TABLE "Address" ADD CONSTRAINT "Address_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "Product" ADD CONSTRAINT "Product_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES "Category"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "CartItem" ADD CONSTRAINT "CartItem_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "CartItem" ADD CONSTRAINT "CartItem_productId_fkey" FOREIGN KEY ("productId") REFERENCES "Product"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "Order" ADD CONSTRAINT "Order_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "OrderItem" ADD CONSTRAINT "OrderItem_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "Order"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "OrderItem" ADD CONSTRAINT "OrderItem_productId_fkey" FOREIGN KEY ("productId") REFERENCES "Product"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "PaymentRecord" ADD CONSTRAINT "PaymentRecord_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "Order"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "TransferProof" ADD CONSTRAINT "TransferProof_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "Order"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ProductComment" ADD CONSTRAINT "ProductComment_productId_fkey" FOREIGN KEY ("productId") REFERENCES "Product"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ProductRating" ADD CONSTRAINT "ProductRating_productId_fkey" FOREIGN KEY ("productId") REFERENCES "Product"("id") ON DELETE CASCADE ON UPDATE CASCADE;

INSERT INTO "User" ("id", "email", "password", "fullName", "role", "createdAt", "updatedAt") VALUES
('clq0vhgyj0000usr01maria01', 'maria.lopez@email.gt', '$2a$10$8K1pP0Z8xYzQvN3mH4jK5eL6wR7tU8iO9pA0sD1fG2hJ3kL4mN5oP6qR7sT', 'María López', 'CUSTOMER', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('clq0vhgyj0000usr02carlos1', 'carlos.perez@email.gt', '$2a$10$9L2qQ1A9yZaRwO4nI5kL6fM7xS8uV9jP0qB1tE2gH3iJ4kL5mN6oP7qR8sU', 'Carlos Pérez', 'CUSTOMER', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('clq0vhgyj0000usr03ana0001', 'ana.morales@email.gt', '$2a$10$0M3rR2B0zAbSxP5oJ6lM7gN8yT9wX0kQ1rC2uF3hI4jK5lM6nO8pQ9sV', 'Ana Morales', 'CUSTOMER', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

INSERT INTO "Address" ("id", "userId", "label", "line1", "line2", "department", "municipality", "colony", "phone", "createdAt") VALUES
('clq0addr00000000000000001', 'clq0vhgyj0000usr01maria01', 'Casa', 'Diagonal 6 12-45', 'Edificio azul, 3er nivel', 'Guatemala', 'Guatemala', 'Zona 10', '+50230001234', CURRENT_TIMESTAMP),
('clq0addr00000000000000002', 'clq0vhgyj0000usr02carlos1', 'Trabajo', '5ta Calle Poniente 18', NULL, 'Sacatepéquez', 'Antigua Guatemala', 'Centro', '+50230005678', CURRENT_TIMESTAMP);

INSERT INTO "Category" ("id", "name", "slug", "description", "createdAt") VALUES
('clq0cat01xxxxxxxxxxxxxx01', 'Alimento para perros', 'alimento-perros', 'Croquetas, húmedos y snacks caninos', CURRENT_TIMESTAMP),
('clq0cat02xxxxxxxxxxxxxx02', 'Alimento para gatos', 'alimento-gatos', 'Croquetas y latitas felinas', CURRENT_TIMESTAMP),
('clq0cat03xxxxxxxxxxxxxx03', 'Juguetes', 'juguetes', 'Juguetes interactivos y masticables', CURRENT_TIMESTAMP),
('clq0cat04xxxxxxxxxxxxxx04', 'Higiene y cuidado', 'higiene-cuidado', 'Shampoos, cepillos y areneros', CURRENT_TIMESTAMP),
('clq0cat05xxxxxxxxxxxxxx05', 'Accesorios', 'accesorios', 'Correas, camas y transportadoras', CURRENT_TIMESTAMP);

INSERT INTO "Product" ("id", "categoryId", "name", "description", "price", "stock", "imageUrl", "sku", "createdAt", "updatedAt") VALUES
('clq0p001xxxxxxxxxxxxxxx01', 'clq0cat01xxxxxxxxxxxxxx01', 'Croquetas Adulto Razas Medianas 15kg', 'Balance completo con pollo y arroz', 385.00, 40, NULL, 'CP-DOG-AD-15K', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('clq0p002xxxxxxxxxxxxxxx02', 'clq0cat01xxxxxxxxxxxxxx01', 'Croquetas Cachorro 8kg', 'DHA para desarrollo', 298.50, 25, NULL, 'CP-DOG-PUP-8K', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('clq0p003xxxxxxxxxxxxxxx03', 'clq0cat01xxxxxxxxxxxxxx01', 'Snack Dental Perro 500g', 'Reduce sarro', 89.00, 60, NULL, 'CP-DOG-SN-500', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('clq0p004xxxxxxxxxxxxxxx04', 'clq0cat01xxxxxxxxxxxxxx01', 'Alimento húmedo perro 12 latas', 'Sabor carne', 156.00, 30, NULL, 'CP-DOG-WET-12', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('clq0p005xxxxxxxxxxxxxxx05', 'clq0cat02xxxxxxxxxxxxxx02', 'Croquetas Gato Adulto 7kg', 'Control bolas de pelo', 312.00, 35, NULL, 'CP-CAT-AD-7K', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('clq0p006xxxxxxxxxxxxxxx06', 'clq0cat02xxxxxxxxxxxxxx02', 'Latitas gato atún 24u', 'En salsa', 198.00, 50, NULL, 'CP-CAT-TUN-24', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('clq0p007xxxxxxxxxxxxxxx07', 'clq0cat02xxxxxxxxxxxxxx02', 'Croquetas gato esterilizado 3.5kg', 'Bajo en calorías', 165.00, 22, NULL, 'CP-CAT-ST-35', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('clq0p008xxxxxxxxxxxxxxx08', 'clq0cat03xxxxxxxxxxxxxx03', 'Pelota caucho resistente', 'Talla M', 45.00, 80, NULL, 'CP-TOY-BALL-M', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('clq0p009xxxxxxxxxxxxxxx09', 'clq0cat03xxxxxxxxxxxxxx03', 'Kong rellenable L', 'Caucho natural', 125.00, 15, NULL, 'CP-TOY-KONG-L', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('clq0p010xxxxxxxxxxxxxxx10', 'clq0cat03xxxxxxxxxxxxxx03', 'Caña pluma gato', 'Varilla extensible', 32.00, 100, NULL, 'CP-TOY-WAND-01', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('clq0p011xxxxxxxxxxxxxxx11', 'clq0cat04xxxxxxxxxxxxxx04', 'Shampoo antipulgas 500ml', 'Perros y gatos', 78.00, 40, NULL, 'CP-HYG-SH-500', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('clq0p012xxxxxxxxxxxxxxx12', 'clq0cat04xxxxxxxxxxxxxx04', 'Arena aglutinante 10kg', 'Control olores', 95.00, 28, NULL, 'CP-HYG-SAND10', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('clq0p013xxxxxxxxxxxxxxx13', 'clq0cat04xxxxxxxxxxxxxx04', 'Cepillo doble cara', 'Pelaje largo', 42.00, 55, NULL, 'CP-HYG-BRUSH', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('clq0p014xxxxxxxxxxxxxxx14', 'clq0cat05xxxxxxxxxxxxxx05', 'Correa retráctil 5m', 'Hasta 25kg', 118.00, 20, NULL, 'CP-ACC-LEASH5', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('clq0p015xxxxxxxxxxxxxxx15', 'clq0cat05xxxxxxxxxxxxxx05', 'Cama ortopédica M', 'Espuma visco', 245.00, 12, NULL, 'CP-ACC-BED-M', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

INSERT INTO "ShippingZone" ("id", "zone", "department", "municipality", "colony", "price", "createdAt") VALUES
('clq0sz01xxxxxxxxxxxxxxx01', 'Capital Z1', 'Guatemala', 'Guatemala', 'Zona 1', 25.00, CURRENT_TIMESTAMP),
('clq0sz02xxxxxxxxxxxxxxx02', 'Capital Z10', 'Guatemala', 'Guatemala', 'Zona 10', 22.00, CURRENT_TIMESTAMP),
('clq0sz03xxxxxxxxxxxxxxx03', 'Capital Z14', 'Guatemala', 'Guatemala', 'Zona 14', 20.00, CURRENT_TIMESTAMP),
('clq0sz04xxxxxxxxxxxxxxx04', 'Antigua Centro', 'Sacatepéquez', 'Antigua Guatemala', 'Centro Histórico', 35.00, CURRENT_TIMESTAMP),
('clq0sz05xxxxxxxxxxxxxxx05', 'Escuintla', 'Escuintla', 'Escuintla', 'Centro', 40.00, CURRENT_TIMESTAMP),
('clq0sz06xxxxxxxxxxxxxxx06', 'Xela Z1', 'Quetzaltenango', 'Quetzaltenango', 'Zona 1', 45.00, CURRENT_TIMESTAMP),
('clq0sz07xxxxxxxxxxxxxxx07', 'Huehue Centro', 'Huehuetenango', 'Huehuetenango', 'Centro', 50.00, CURRENT_TIMESTAMP),
('clq0sz08xxxxxxxxxxxxxxx08', 'Cobán', 'Alta Verapaz', 'Cobán', 'Centro', 55.00, CURRENT_TIMESTAMP),
('clq0sz09xxxxxxxxxxxxxxx09', 'Flores', 'Petén', 'Flores', 'Centro', 62.00, CURRENT_TIMESTAMP),
('clq0sz10xxxxxxxxxxxxxxx10', 'Puerto Barrios', 'Izabal', 'Puerto Barrios', 'Centro', 68.00, CURRENT_TIMESTAMP);

INSERT INTO "CompanyBankAccount" ("id", "bankName", "accountHolder", "accountNumber", "accountType", "isActive", "displayOrder") VALUES
('clq0bank00000000000000001', 'Banco Industrial', 'CrunchyPaws S.A.', '01234567890123456789', 'MONETARIA', true, 0);

INSERT INTO "Order" ("id", "orderNumber", "userId", "status", "paymentMethod", "recipientName", "recipientPhone", "line1", "line2", "department", "municipality", "colony", "shippingPrice", "subtotal", "total", "paymentExpiresAt", "createdAt", "updatedAt") VALUES
('clq0ord000000000000000001', 'CP-2025-00001', 'clq0vhgyj0000usr01maria01', 'PAID', 'CASH_ON_DELIVERY', 'María López', '+50230001234', 'Diagonal 6 12-45', 'Edificio azul', 'Guatemala', 'Guatemala', 'Zona 10', 22.00, 631.00, 653.00, NULL, CURRENT_TIMESTAMP - INTERVAL '2 days', CURRENT_TIMESTAMP),
('clq0ord000000000000000002', 'CP-2025-00002', 'clq0vhgyj0000usr02carlos1', 'PENDING_PAYMENT', 'BANK_TRANSFER', 'Carlos Pérez', '+50230005678', '5ta Calle Poniente 18', NULL, 'Sacatepéquez', 'Antigua Guatemala', 'Centro', 35.00, 494.00, 529.00, CURRENT_TIMESTAMP + INTERVAL '24 hours', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

INSERT INTO "OrderItem" ("id", "orderId", "productId", "quantity", "unitPrice") VALUES
('clq0oi01xxxxxxxxxxxxxxx01', 'clq0ord000000000000000001', 'clq0p001xxxxxxxxxxxxxxx01', 1, 385.00),
('clq0oi02xxxxxxxxxxxxxxx02', 'clq0ord000000000000000001', 'clq0p008xxxxxxxxxxxxxxx08', 2, 45.00),
('clq0oi03xxxxxxxxxxxxxxx03', 'clq0ord000000000000000001', 'clq0p011xxxxxxxxxxxxxxx11', 2, 78.00),
('clq0oi04xxxxxxxxxxxxxxx04', 'clq0ord000000000000000002', 'clq0p005xxxxxxxxxxxxxxx05', 1, 312.00),
('clq0oi05xxxxxxxxxxxxxxx05', 'clq0ord000000000000000002', 'clq0p014xxxxxxxxxxxxxxx14', 1, 118.00),
('clq0oi06xxxxxxxxxxxxxxx06', 'clq0ord000000000000000002', 'clq0p010xxxxxxxxxxxxxxx10', 2, 32.00);

INSERT INTO "PaymentRecord" ("id", "orderId", "method", "status", "amount", "createdAt") VALUES
('clq0pay000000000000000001', 'clq0ord000000000000000001', 'CASH_ON_DELIVERY', 'COMPLETED', 653.00, CURRENT_TIMESTAMP - INTERVAL '2 days'),
('clq0pay000000000000000002', 'clq0ord000000000000000002', 'BANK_TRANSFER', 'PENDING', 529.00, CURRENT_TIMESTAMP);

INSERT INTO "TransferProof" ("id", "orderId", "userId", "filePath", "uploadedAt", "expiresAt") VALUES
('clq0tp01xxxxxxxxxxxxxxx01', 'clq0ord000000000000000002', 'clq0vhgyj0000usr02carlos1', '/uploads/proofs/sample-transfer.jpg', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '24 hours');

INSERT INTO "CartItem" ("id", "userId", "guestSessionId", "productId", "quantity", "createdAt", "updatedAt") VALUES
('clq0ci01xxxxxxxxxxxxxxx01', 'clq0vhgyj0000usr03ana0001', NULL, 'clq0p006xxxxxxxxxxxxxxx06', 2, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('clq0ci02xxxxxxxxxxxxxxx02', 'clq0vhgyj0000usr03ana0001', NULL, 'clq0p012xxxxxxxxxxxxxxx12', 1, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

INSERT INTO "ProductComment" ("id", "productId", "body", "createdAt") VALUES
('clq0pc01xxxxxxxxxxxxxxx01', 'clq0p001xxxxxxxxxxxxxxx01', 'Cliente frecuente pregunta por presentación mayorista', CURRENT_TIMESTAMP),
('clq0pc02xxxxxxxxxxxxxxx02', 'clq0p009xxxxxxxxxxxxxxx09', 'Revisar stock antes de promociones', CURRENT_TIMESTAMP);

INSERT INTO "ProductRating" ("id", "productId", "score", "createdAt") VALUES
('clq0pr01xxxxxxxxxxxxxxx01', 'clq0p001xxxxxxxxxxxxxxx01', 5, CURRENT_TIMESTAMP),
('clq0pr02xxxxxxxxxxxxxxx02', 'clq0p005xxxxxxxxxxxxxxx05', 4, CURRENT_TIMESTAMP),
('clq0pr03xxxxxxxxxxxxxxx03', 'clq0p008xxxxxxxxxxxxxxx08', 5, CURRENT_TIMESTAMP);
