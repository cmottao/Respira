-- AlterTable
ALTER TABLE "consultation" ALTER COLUMN "risk_level" DROP NOT NULL,
ALTER COLUMN "possible_condition" DROP NOT NULL,
ALTER COLUMN "current_stage" DROP NOT NULL;
