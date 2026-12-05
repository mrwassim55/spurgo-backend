import { Controller, Get, Post, Body, UseGuards } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { RolesGuard } from '../../common/guards/roles.guard';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { LegalService } from './legal.service';

@Controller('legal')
export class LegalController {
  constructor(private readonly legalService: LegalService) {}

  @Get('privacy-policy')
  async getPrivacyPolicy() {
    return this.legalService.getPrivacyPolicy();
  }

  @Get('terms-of-service')
  async getTermsOfService() {
    return this.legalService.getTermsOfService();
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('legal')
  @Get('admin/all')
  async getAllForAdmin() {
    return this.legalService.getAllForAdmin();
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('legal')
  @Post('admin/update')
  async updateLegal(@Body() body: any) {
    return this.legalService.updateLegal(body);
  }
}

