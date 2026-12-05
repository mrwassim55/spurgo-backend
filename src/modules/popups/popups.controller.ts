import {
  Controller,
  Get,
  Post,
  Put,
  Delete,
  Patch,
  Param,
  Body,
  Query,
  UseGuards,
  Request,
} from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { PopupsService } from './popups.service';
import { RolesGuard } from '../../common/guards/roles.guard';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';

@Controller('popups')
export class PopupsController {
  constructor(private readonly popupsService: PopupsService) {}

  // Mobile In-App check: Public or authenticated
  @Get('active')
  getActive(@Query('page') page: string, @Query('role') role?: string) {
    return this.popupsService.findActiveForUser(page || 'all', role);
  }

  // Click tracking
  @Post(':id/click')
  recordClick(@Param('id') id: string) {
    return this.popupsService.recordClick(id);
  }

  // Admin Management Endpoints
  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('popups')
  @Get('admin')
  findAllAdmin() {
    return this.popupsService.findAllAdmin();
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('popups')
  @Get('admin/:id')
  findOneAdmin(@Param('id') id: string) {
    return this.popupsService.findOne(id);
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('popups')
  @Post('admin')
  createAdmin(@Body() body: any) {
    return this.popupsService.create(body);
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('popups')
  @Put('admin/:id')
  updateAdmin(@Param('id') id: string, @Body() body: any) {
    return this.popupsService.update(id, body);
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('popups')
  @Delete('admin/:id')
  deleteAdmin(@Param('id') id: string) {
    return this.popupsService.delete(id);
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('popups')
  @Patch('admin/:id/toggle')
  toggleAdmin(@Param('id') id: string) {
    return this.popupsService.toggleActive(id);
  }
}
