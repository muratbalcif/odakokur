import { Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { config } from '../../config/config';
import { IdentityController } from './identity.controller';
import { IdentityService } from './identity.service';
import { MailService } from './mail.service';
import { SocialService } from './social.service';

@Module({
  imports: [JwtModule.register({ secret: config.jwtSecret, signOptions: { algorithm: 'HS256' } })],
  controllers: [IdentityController],
  providers: [IdentityService, MailService, SocialService],
  exports: [JwtModule],
})
export class IdentityModule {}
