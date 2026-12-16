-- CreateTable
CREATE TABLE "learning_profiles" (
    "learnerId" UUID NOT NULL,
    "levelOffset" INTEGER NOT NULL DEFAULT 0,
    "levelChangedAt" TIMESTAMPTZ(3),
    "rulesetVersion" TEXT NOT NULL,
    "result" JSONB NOT NULL,
    "evaluatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "learning_profiles_pkey" PRIMARY KEY ("learnerId")
);

-- CreateTable
CREATE TABLE "learning_plans" (
    "id" UUID NOT NULL,
    "learnerId" UUID NOT NULL,
    "day" TEXT NOT NULL,
    "rulesetVersion" TEXT NOT NULL,
    "targetMinutes" INTEGER NOT NULL,
    "tasks" JSONB NOT NULL,
    "messages" JSONB NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "learning_plans_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "learning_decisions" (
    "id" UUID NOT NULL,
    "learnerId" UUID NOT NULL,
    "type" TEXT NOT NULL,
    "selected" TEXT,
    "reason" TEXT NOT NULL,
    "ruleCode" TEXT NOT NULL,
    "ruleVersion" TEXT NOT NULL,
    "input" JSONB NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "learning_decisions_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "learning_plans_learnerId_day_key" ON "learning_plans"("learnerId", "day");

-- CreateIndex
CREATE INDEX "learning_decisions_learnerId_createdAt_idx" ON "learning_decisions"("learnerId", "createdAt");

-- AddForeignKey
ALTER TABLE "learning_profiles" ADD CONSTRAINT "learning_profiles_learnerId_fkey" FOREIGN KEY ("learnerId") REFERENCES "learners"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "learning_plans" ADD CONSTRAINT "learning_plans_learnerId_fkey" FOREIGN KEY ("learnerId") REFERENCES "learners"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "learning_decisions" ADD CONSTRAINT "learning_decisions_learnerId_fkey" FOREIGN KEY ("learnerId") REFERENCES "learners"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "learning_profiles" ADD CONSTRAINT "learning_profiles_offset" CHECK ("levelOffset" IN (0, -1));
