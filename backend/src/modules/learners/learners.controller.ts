import { Body, Controller, Delete, Get, HttpCode, Param, ParseUUIDPipe, Patch, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { ApiData, Auth, CurrentAuth } from '../../common/http';
import { requireRecentLogin } from '../identity/identity.service';
import { ConsentDto, CreateLearnerDto, LearnerDto, UpdateLearnerDto } from './learners.dto';
import { learnerView, LearnersService } from './learners.service';

@ApiTags('learners')
@ApiBearerAuth()
@Controller('learners')
export class LearnersController {
  constructor(private readonly learners: LearnersService) {}

  /** Profil açar; çocuk profilinde veli onayı aynı istekte verilir */
  @ApiData(LearnerDto, { status: 201 }) @Post()
  create(@CurrentAuth() a: Auth, @Body() d: CreateLearnerDto) {
    return this.learners.create(a.userId, d);
  }

  /** Hesabın profilleri */
  @ApiData(LearnerDto, { list: true }) @Get()
  list(@CurrentAuth() a: Auth) {
    return this.learners.list(a.userId);
  }

  /** Tek profil */
  @ApiData(LearnerDto) @Get(':id')
  async get(@CurrentAuth() a: Auth, @Param('id', ParseUUIDPipe) id: string) {
    return learnerView(await this.learners.requireOwned(a.userId, id));
  }

  /** Profili günceller */
  @ApiData(LearnerDto) @Patch(':id')
  update(@CurrentAuth() a: Auth, @Param('id', ParseUUIDPipe) id: string, @Body() d: UpdateLearnerDto) {
    return this.learners.update(a.userId, id, d);
  }

  /** Profili ve bütün kayıtlarını kalıcı siler; yeni giriş ister */
  @HttpCode(204) @Delete(':id')
  async remove(@CurrentAuth() a: Auth, @Param('id', ParseUUIDPipe) id: string) {
    requireRecentLogin(a);
    await this.learners.remove(a.userId, id);
  }

  /** Veli onayını verir veya geri çeker */
  @HttpCode(200) @ApiData(LearnerDto) @Post(':id/consents')
  consent(@CurrentAuth() a: Auth, @Param('id', ParseUUIDPipe) id: string, @Body() d: ConsentDto) {
    // Geri çekme kayıtları siler; açık kalan telefonda çocuk bunu yapamasın.
    requireRecentLogin(a);
    return this.learners.consent(a.userId, id, d);
  }
}
