/*
  Warnings:

  - You are about to drop the column `chat_id` on the `message` table. All the data in the column will be lost.
  - You are about to drop the column `metadata` on the `message` table. All the data in the column will be lost.
  - You are about to drop the column `sender_id` on the `message` table. All the data in the column will be lost.
  - You are about to drop the `chat` table. If the table is not empty, all the data it contains will be lost.
  - Added the required column `consultation_id` to the `message` table without a default value. This is not possible if the table is not empty.
  - Added the required column `role` to the `message` table without a default value. This is not possible if the table is not empty.

*/
-- CreateEnum
CREATE TYPE "message_role" AS ENUM ('USER', 'ASSISTANT');

-- DropForeignKey
ALTER TABLE "chat" DROP CONSTRAINT "chat_consultation_id_fkey";

-- DropForeignKey
ALTER TABLE "message" DROP CONSTRAINT "message_chat_id_fkey";

-- DropForeignKey
ALTER TABLE "message" DROP CONSTRAINT "message_sender_id_fkey";

-- AlterTable
ALTER TABLE "message" DROP COLUMN "chat_id",
DROP COLUMN "metadata",
DROP COLUMN "sender_id",
ADD COLUMN     "consultation_id" UUID NOT NULL,
ADD COLUMN     "role" "message_role" NOT NULL;

-- DropTable
DROP TABLE "chat";

-- AddForeignKey
ALTER TABLE "message" ADD CONSTRAINT "message_consultation_id_fkey" FOREIGN KEY ("consultation_id") REFERENCES "consultation"("id") ON DELETE CASCADE ON UPDATE CASCADE;
