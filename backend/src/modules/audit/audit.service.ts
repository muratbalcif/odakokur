import { Injectable } from '@nestjs/common';
import { Db } from '../../database/prisma.service';

export type AuditAction =
  | 'user.registered' | 'user.login' | 'user.logout' | 'user.session_revoked' | 'user.refresh_reuse' | 'user.password_changed' | 'user.password_reset'
  | 'user.updated' | 'user.exported' | 'user.deleted' | 'learner.created' | 'learner.updated' | 'learner.deleted' | 'consent.granted' | 'consent.withdrawn';

/** Yalnızca kimlikler yazılır; e-posta, ad veya eski/yeni değer yazılmaz. */
@Injectable()
export class AuditService {
  record(db: Db, action: AuditAction, userId: string, subjectId?: string) {
    return db.auditLog.create({ data: { action, userId, subjectId } });
  }
}
