-- CreateTable
CREATE TABLE "pre_existing_conditions" (
    "id" TEXT NOT NULL,
    "child_id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT NOT NULL,

    CONSTRAINT "pre_existing_conditions_pkey" PRIMARY KEY ("id")
);

-- AddForeignKey
ALTER TABLE "pre_existing_conditions" ADD CONSTRAINT "pre_existing_conditions_child_id_fkey" FOREIGN KEY ("child_id") REFERENCES "children"("id") ON DELETE CASCADE ON UPDATE CASCADE;
