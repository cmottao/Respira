/*
  Warnings:

  - You are about to drop the column `allergies` on the `children` table. All the data in the column will be lost.
  - You are about to drop the column `chronic_conditions` on the `children` table. All the data in the column will be lost.
  - You are about to drop the column `has_asthma` on the `children` table. All the data in the column will be lost.
  - You are about to drop the column `name` on the `children` table. All the data in the column will be lost.
  - Added the required column `first_name` to the `children` table without a default value. This is not possible if the table is not empty.
  - Added the required column `height` to the `children` table without a default value. This is not possible if the table is not empty.
  - Added the required column `last_name` to the `children` table without a default value. This is not possible if the table is not empty.
  - Added the required column `status` to the `children` table without a default value. This is not possible if the table is not empty.

*/
-- AlterTable
ALTER TABLE "children" DROP COLUMN "allergies",
DROP COLUMN "chronic_conditions",
DROP COLUMN "has_asthma",
DROP COLUMN "name",
ADD COLUMN     "first_name" TEXT NOT NULL,
ADD COLUMN     "height" DOUBLE PRECISION NOT NULL,
ADD COLUMN     "last_name" TEXT NOT NULL,
ADD COLUMN     "status" TEXT NOT NULL;
