/*
  Warnings:

  - You are about to drop the column `current_stage` on the `chat` table. All the data in the column will be lost.
  - You are about to drop the `pre_existing_condition` table. If the table is not empty, all the data it contains will be lost.
  - You are about to drop the `report` table. If the table is not empty, all the data it contains will be lost.
  - Added the required column `current_stage` to the `consultation` table without a default value. This is not possible if the table is not empty.

*/
-- DropForeignKey
ALTER TABLE "pre_existing_condition" DROP CONSTRAINT "pre_existing_condition_child_id_fkey";

-- DropForeignKey
ALTER TABLE "report" DROP CONSTRAINT "report_consultation_id_fkey";

-- AlterTable
ALTER TABLE "chat" DROP COLUMN "current_stage";

-- AlterTable
ALTER TABLE "consultation" ADD COLUMN "current_stage" TEXT NOT NULL DEFAULT '';
ALTER TABLE "consultation" ALTER COLUMN "current_stage" DROP DEFAULT;

-- DropTable
DROP TABLE "pre_existing_condition";

-- DropTable
DROP TABLE "report";

-- CreateTable
CREATE TABLE "condition" (
    "id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT NOT NULL,

    CONSTRAINT "condition_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "child_has_condition" (
    "child_id" UUID NOT NULL,
    "condition_id" UUID NOT NULL,

    CONSTRAINT "child_has_condition_pkey" PRIMARY KEY ("child_id","condition_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "condition_name_key" ON "condition"("name");

-- AddForeignKey
ALTER TABLE "child_has_condition" ADD CONSTRAINT "child_has_condition_child_id_fkey" FOREIGN KEY ("child_id") REFERENCES "child"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "child_has_condition" ADD CONSTRAINT "child_has_condition_condition_id_fkey" FOREIGN KEY ("condition_id") REFERENCES "condition"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "message" ADD CONSTRAINT "message_sender_id_fkey" FOREIGN KEY ("sender_id") REFERENCES "user"("id") ON DELETE CASCADE ON UPDATE CASCADE;
