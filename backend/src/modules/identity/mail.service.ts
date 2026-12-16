import { Injectable, Logger } from '@nestjs/common';
import { createTransport } from 'nodemailer';
import { config } from '../../config/config';

@Injectable()
export class MailService {
  private readonly log = new Logger('Mail');
  private readonly smtp = config.smtpUrl ? createTransport(config.smtpUrl) : null;

  /**
   * Yanıt süresi e-postanın kayıtlı olup olmadığını ele vermesin diye beklenmez.
   * shortcut: gönderim kuyruksuz, sunucu o an kapanırsa kod gitmez ve kullanıcı yenisini ister; hacim artınca kuyruğa alınmalı.
   */
  send(to: string, subject: string, text: string) {
    void this.deliver(to, subject, text).catch((e: Error) => this.log.error(`E-posta gönderilemedi: ${e.name}`));
  }

  protected async deliver(to: string, subject: string, text: string) {
    if (this.smtp) await this.smtp.sendMail({ from: config.mailFrom, to, subject, text });
    else this.log.warn(`SMTP yok, yalnızca geliştirme: ${text}`);
  }
}
