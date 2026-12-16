-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "EmailCodeKind" AS ENUM ('VERIFY', 'RESET');

-- CreateEnum
CREATE TYPE "ProfileType" AS ENUM ('SELF', 'CHILD');

-- CreateEnum
CREATE TYPE "AgeBand" AS ENUM ('AGE_6_8', 'AGE_9_12', 'AGE_13_17', 'AGE_18_PLUS');

-- CreateEnum
CREATE TYPE "ConsentAction" AS ENUM ('GRANTED', 'WITHDRAWN');

-- CreateEnum
CREATE TYPE "ContentType" AS ENUM ('READING');

-- CreateTable
CREATE TABLE "users" (
    "id" UUID NOT NULL,
    "email" TEXT NOT NULL,
    "passwordHash" TEXT,
    "firstName" TEXT,
    "lastName" TEXT,
    "emailVerifiedAt" TIMESTAMPTZ(3),
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "auth_accounts" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "provider" TEXT NOT NULL,
    "subject" TEXT NOT NULL,

    CONSTRAINT "auth_accounts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "auth_sessions" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "refreshHash" TEXT NOT NULL,
    "previousHash" TEXT,
    "rotatedAt" TIMESTAMPTZ(3),
    "deviceName" TEXT,
    "authenticatedAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastUsedAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "auth_sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "email_codes" (
    "userId" UUID NOT NULL,
    "kind" "EmailCodeKind" NOT NULL,
    "codeHash" TEXT NOT NULL,
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "expiresAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "email_codes_pkey" PRIMARY KEY ("userId","kind")
);

-- CreateTable
CREATE TABLE "learners" (
    "id" UUID NOT NULL,
    "ownerUserId" UUID NOT NULL,
    "profileType" "ProfileType" NOT NULL,
    "nickname" TEXT NOT NULL,
    "ageBand" "AgeBand" NOT NULL,
    "avatar" TEXT,
    "goalMinutes" INTEGER NOT NULL DEFAULT 10,
    "consentVersion" TEXT,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "learners_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "consents" (
    "id" UUID NOT NULL,
    "learnerId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "textVersion" TEXT NOT NULL,
    "action" "ConsentAction" NOT NULL,
    "at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "consents_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "contents" (
    "id" UUID NOT NULL,
    "slug" TEXT NOT NULL,
    "type" "ContentType" NOT NULL,
    "level" INTEGER NOT NULL,
    "ageMin" INTEGER NOT NULL,
    "ageMax" INTEGER,
    "region" INTEGER,

    CONSTRAINT "contents_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "content_versions" (
    "id" UUID NOT NULL,
    "contentId" UUID NOT NULL,
    "version" INTEGER NOT NULL,
    "title" TEXT NOT NULL,
    "text" TEXT NOT NULL,
    "wordCount" INTEGER NOT NULL,
    "words" JSONB NOT NULL,
    "ordering" JSONB NOT NULL,
    "publishedAt" TIMESTAMPTZ(3),

    CONSTRAINT "content_versions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "content_questions" (
    "id" UUID NOT NULL,
    "contentVersionId" UUID NOT NULL,
    "position" INTEGER NOT NULL,
    "prompt" TEXT NOT NULL,
    "options" TEXT[],
    "answer" INTEGER NOT NULL,

    CONSTRAINT "content_questions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "reading_sessions" (
    "id" UUID NOT NULL,
    "learnerId" UUID NOT NULL,
    "contentVersionId" UUID NOT NULL,
    "idempotencyKey" UUID NOT NULL,
    "startedAt" TIMESTAMPTZ(3) NOT NULL,
    "completedAt" TIMESTAMPTZ(3) NOT NULL,
    "activeMs" INTEGER NOT NULL,
    "answers" INTEGER[],
    "comprehensionCorrect" INTEGER NOT NULL,
    "comprehensionTotal" INTEGER NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "reading_sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "exercises" (
    "id" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "title" TEXT NOT NULL,

    CONSTRAINT "exercises_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "exercise_versions" (
    "id" UUID NOT NULL,
    "exerciseId" UUID NOT NULL,
    "version" INTEGER NOT NULL,
    "rules" JSONB NOT NULL,

    CONSTRAINT "exercise_versions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "exercise_sessions" (
    "id" UUID NOT NULL,
    "learnerId" UUID NOT NULL,
    "exerciseVersionId" UUID NOT NULL,
    "contentVersionId" UUID,
    "idempotencyKey" UUID NOT NULL,
    "stage" INTEGER,
    "errors" INTEGER NOT NULL,
    "activeMs" INTEGER NOT NULL,
    "startedAt" TIMESTAMPTZ(3) NOT NULL,
    "completedAt" TIMESTAMPTZ(3) NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "exercise_sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "audit_logs" (
    "id" UUID NOT NULL,
    "userId" UUID,
    "action" TEXT NOT NULL,
    "subjectId" UUID,
    "at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "audit_logs_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE INDEX "auth_accounts_userId_idx" ON "auth_accounts"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "auth_accounts_provider_subject_key" ON "auth_accounts"("provider", "subject");

-- CreateIndex
CREATE INDEX "auth_sessions_userId_idx" ON "auth_sessions"("userId");

-- CreateIndex
CREATE INDEX "learners_ownerUserId_idx" ON "learners"("ownerUserId");

-- CreateIndex
CREATE INDEX "consents_learnerId_at_idx" ON "consents"("learnerId", "at");

-- CreateIndex
CREATE UNIQUE INDEX "contents_slug_key" ON "contents"("slug");

-- CreateIndex
CREATE UNIQUE INDEX "contents_level_region_key" ON "contents"("level", "region");

-- CreateIndex
CREATE UNIQUE INDEX "content_versions_contentId_version_key" ON "content_versions"("contentId", "version");

-- CreateIndex
CREATE UNIQUE INDEX "content_questions_contentVersionId_position_key" ON "content_questions"("contentVersionId", "position");

-- CreateIndex
CREATE INDEX "reading_sessions_learnerId_completedAt_idx" ON "reading_sessions"("learnerId", "completedAt");

-- CreateIndex
CREATE UNIQUE INDEX "reading_sessions_learnerId_idempotencyKey_key" ON "reading_sessions"("learnerId", "idempotencyKey");

-- CreateIndex
CREATE UNIQUE INDEX "exercises_code_key" ON "exercises"("code");

-- CreateIndex
CREATE UNIQUE INDEX "exercise_versions_exerciseId_version_key" ON "exercise_versions"("exerciseId", "version");

-- CreateIndex
CREATE INDEX "exercise_sessions_learnerId_completedAt_idx" ON "exercise_sessions"("learnerId", "completedAt");

-- CreateIndex
CREATE UNIQUE INDEX "exercise_sessions_learnerId_idempotencyKey_key" ON "exercise_sessions"("learnerId", "idempotencyKey");

-- CreateIndex
CREATE INDEX "audit_logs_userId_at_idx" ON "audit_logs"("userId", "at");

-- AddForeignKey
ALTER TABLE "auth_accounts" ADD CONSTRAINT "auth_accounts_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "auth_sessions" ADD CONSTRAINT "auth_sessions_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "email_codes" ADD CONSTRAINT "email_codes_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "learners" ADD CONSTRAINT "learners_ownerUserId_fkey" FOREIGN KEY ("ownerUserId") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "consents" ADD CONSTRAINT "consents_learnerId_fkey" FOREIGN KEY ("learnerId") REFERENCES "learners"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "content_versions" ADD CONSTRAINT "content_versions_contentId_fkey" FOREIGN KEY ("contentId") REFERENCES "contents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "content_questions" ADD CONSTRAINT "content_questions_contentVersionId_fkey" FOREIGN KEY ("contentVersionId") REFERENCES "content_versions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reading_sessions" ADD CONSTRAINT "reading_sessions_learnerId_fkey" FOREIGN KEY ("learnerId") REFERENCES "learners"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reading_sessions" ADD CONSTRAINT "reading_sessions_contentVersionId_fkey" FOREIGN KEY ("contentVersionId") REFERENCES "content_versions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "exercise_versions" ADD CONSTRAINT "exercise_versions_exerciseId_fkey" FOREIGN KEY ("exerciseId") REFERENCES "exercises"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "exercise_sessions" ADD CONSTRAINT "exercise_sessions_learnerId_fkey" FOREIGN KEY ("learnerId") REFERENCES "learners"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "exercise_sessions" ADD CONSTRAINT "exercise_sessions_exerciseVersionId_fkey" FOREIGN KEY ("exerciseVersionId") REFERENCES "exercise_versions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "exercise_sessions" ADD CONSTRAINT "exercise_sessions_contentVersionId_fkey" FOREIGN KEY ("contentVersionId") REFERENCES "content_versions"("id") ON DELETE SET NULL ON UPDATE CASCADE;


-- Prisma'nın ifade edemediği kurallar
ALTER TABLE "learners" ADD CONSTRAINT "learners_age_matches_type" CHECK (("profileType" = 'SELF') = ("ageBand" = 'AGE_18_PLUS'));
ALTER TABLE "learners" ADD CONSTRAINT "learners_goal" CHECK ("goalMinutes" BETWEEN 5 AND 60);
CREATE UNIQUE INDEX "learners_one_self_per_user" ON "learners"("ownerUserId") WHERE "profileType" = 'SELF';
ALTER TABLE "reading_sessions" ADD CONSTRAINT "reading_sessions_valid" CHECK ("activeMs" > 0 AND "completedAt" >= "startedAt" AND "comprehensionTotal" > 0 AND "comprehensionCorrect" BETWEEN 0 AND "comprehensionTotal");
ALTER TABLE "exercise_sessions" ADD CONSTRAINT "exercise_sessions_valid" CHECK ("activeMs" > 0 AND "completedAt" >= "startedAt" AND "errors" >= 0 AND "stage" >= 1);

-- Yayımlanan sürüm ve soruları değiştirilemez
CREATE FUNCTION reject_published_version() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF OLD."publishedAt" IS NOT NULL THEN RAISE EXCEPTION 'published content version is immutable'; END IF;
  RETURN COALESCE(NEW, OLD);
END $$;
CREATE TRIGGER "content_versions_immutable" BEFORE UPDATE OR DELETE ON "content_versions" FOR EACH ROW EXECUTE FUNCTION reject_published_version();
CREATE FUNCTION reject_published_question() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF EXISTS (SELECT 1 FROM "content_versions" v WHERE v."id" IN (OLD."contentVersionId", NEW."contentVersionId") AND v."publishedAt" IS NOT NULL) THEN RAISE EXCEPTION 'published content version is immutable'; END IF;
  RETURN COALESCE(NEW, OLD);
END $$;
CREATE TRIGGER "content_questions_immutable" BEFORE INSERT OR UPDATE OR DELETE ON "content_questions" FOR EACH ROW EXECUTE FUNCTION reject_published_question();
