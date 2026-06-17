/*
  Warnings:

  - You are about to drop the column `notes` on the `consultations` table. All the data in the column will be lost.
  - You are about to drop the column `recommendations` on the `consultations` table. All the data in the column will be lost.
  - You are about to drop the column `severity` on the `consultations` table. All the data in the column will be lost.
  - You are about to drop the column `symptoms` on the `consultations` table. All the data in the column will be lost.
  - Added the required column `risk_level` to the `consultations` table without a default value. This is not possible if the table is not empty.
  - Added the required column `started_at` to the `consultations` table without a default value. This is not possible if the table is not empty.
  - Added the required column `status` to the `consultations` table without a default value. This is not possible if the table is not empty.

*/
-- AlterTable
ALTER TABLE "consultations" DROP COLUMN "notes",
DROP COLUMN "recommendations",
DROP COLUMN "severity",
DROP COLUMN "symptoms",
ADD COLUMN     "closed_at" TIMESTAMP(3),
ADD COLUMN     "possible_condition" TEXT,
ADD COLUMN     "risk_level" TEXT NOT NULL,
ADD COLUMN     "started_at" TIMESTAMP(3) NOT NULL,
ADD COLUMN     "status" TEXT NOT NULL;

-- CreateTable
CREATE TABLE "chats" (
    "id" TEXT NOT NULL,
    "consultation_id" TEXT NOT NULL,
    "current_stage" TEXT NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "chats_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "messages" (
    "id" TEXT NOT NULL,
    "chat_id" TEXT NOT NULL,
    "sender_id" TEXT NOT NULL,
    "content" TEXT NOT NULL,
    "metadata" JSONB,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "messages_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "reports" (
    "id" TEXT NOT NULL,
    "consultation_id" TEXT NOT NULL,
    "summary" TEXT NOT NULL,
    "recommendations" TEXT NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "reports_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "chats_consultation_id_key" ON "chats"("consultation_id");

-- CreateIndex
CREATE UNIQUE INDEX "reports_consultation_id_key" ON "reports"("consultation_id");

-- AddForeignKey
ALTER TABLE "chats" ADD CONSTRAINT "chats_consultation_id_fkey" FOREIGN KEY ("consultation_id") REFERENCES "consultations"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "messages" ADD CONSTRAINT "messages_chat_id_fkey" FOREIGN KEY ("chat_id") REFERENCES "chats"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reports" ADD CONSTRAINT "reports_consultation_id_fkey" FOREIGN KEY ("consultation_id") REFERENCES "consultations"("id") ON DELETE CASCADE ON UPDATE CASCADE;
