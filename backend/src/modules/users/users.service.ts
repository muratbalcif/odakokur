import { Injectable } from '@nestjs/common';
import { Transform } from 'class-transformer';
import { IsOptional, IsString, Length } from 'class-validator';
import { CONSENT_VERSION } from '../../config/config';
import { PrismaService } from '../../database/prisma.service';
import { AuditService } from '../audit/audit.service';


const trim = ({ value }: { value: unknown }) => (typeof value === 'string' ? value.trim() : value);

export class UpdateUserDto {
  @IsOptional() @Transform(trim) @IsString() @Length(1, 60)
  firstName?: string | null;

  @IsOptional() @Transform(trim) @IsString() @Length(1, 60)
  lastName?: string | null;
}

export class UserDto {
  id: string;
  email: string;
  firstName: string | null;
  lastName: string | null;
  createdAt: Date;
  /** Çocuk profili açarken gösterilecek onay metninin sürümü */
  currentConsentVersion: string;
}

const select = { id: true, email: true, firstName: true, lastName: true, createdAt: true } as const;

@Injectable()
export class UsersService {
  constructor(
    private readonly db: PrismaService,
    private readonly audit: AuditService,
  ) {}

  async me(id: string): Promise<UserDto> {
    return { ...(await this.db.user.findUniqueOrThrow({ where: { id }, select })), currentConsentVersion: CONSENT_VERSION };
  }

  async update(id: string, d: UpdateUserDto) {
    await this.db.$transaction(async (tx) => {
      await tx.user.update({ where: { id }, data: { ...d } });
      await this.audit.record(tx, 'user.updated', id, id);
    });
    return this.me(id);
  }

  /** Hesaba bağlı her şey birlikte silinir; geriye yalnızca kişisel veri içermeyen işlem kaydı kalır. */
  async remove(id: string) {
    await this.db.$transaction(async (tx) => {
      await tx.user.delete({ where: { id } });
      await this.audit.record(tx, 'user.deleted', id, id);
    });
  }

  async export(id: string) {
    const content = { include: { contentVersion: { select: { title: true, version: true } } } } as const;
    const user = await this.db.user.findUniqueOrThrow({
      where: { id },
      select: {
        ...select,
        emailVerifiedAt: true,
        accounts: { select: { provider: true, subject: true } },
        sessions: { select: { deviceName: true, authenticatedAt: true, lastUsedAt: true } },
        learners: {
          include: {
            consents: true,
            learningProfile: true,
            learningPlans: true,
            decisions: true,
            readingSessions: content,
            exerciseSessions: { include: { ...content.include, exerciseVersion: { select: { version: true, exercise: { select: { code: true } } } } } },
          },
        },
      },
    });
    const auditLogs = await this.db.auditLog.findMany({ where: { userId: id }, orderBy: { at: 'asc' }, select: { action: true, subjectId: true, at: true } });
    await this.audit.record(this.db, 'user.exported', id, id);
    return { exportedAt: new Date(), user, auditLogs };
  }
}
