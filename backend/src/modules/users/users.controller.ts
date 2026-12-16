import { Body, Controller, Delete, Get, HttpCode, Patch } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { ApiData, Auth, CurrentAuth } from '../../common/http';
import { requireRecentLogin } from '../identity/identity.service';
import { UpdateUserDto, UserDto, UsersService } from './users.service';

@ApiTags('users')
@ApiBearerAuth()
@Controller('users/me')
export class UsersController {
  constructor(private readonly users: UsersService) {}

  /** Hesap bilgileri */
  @ApiData(UserDto) @Get()
  me(@CurrentAuth() a: Auth) {
    return this.users.me(a.userId);
  }

  /** Ad ve soyadı günceller */
  @ApiData(UserDto) @Patch()
  update(@CurrentAuth() a: Auth, @Body() d: UpdateUserDto) {
    return this.users.update(a.userId, d);
  }

  /** Hesaptaki bütün kişisel verileri verir; yeni giriş ister */
  @Get('export')
  export(@CurrentAuth() a: Auth) {
    requireRecentLogin(a);
    return this.users.export(a.userId);
  }

  /** Hesabı ve bütün profilleri kalıcı siler; yeni giriş ister */
  @HttpCode(204) @Delete()
  async remove(@CurrentAuth() a: Auth) {
    requireRecentLogin(a);
    await this.users.remove(a.userId);
  }
}
