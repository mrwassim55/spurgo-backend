import {
  Controller,
  Get,
  Patch,
  Post,
  Body,
  UseGuards,
  Request,
  UnauthorizedException,
  BadRequestException,
  ForbiddenException,
  Param,
  Query,
  Delete,
  UseInterceptors,
  UploadedFiles,
  Res,
} from '@nestjs/common';
import { FilesInterceptor } from '@nestjs/platform-express';
import { AuthGuard } from '@nestjs/passport';
import { UsersService } from './users.service';
import { CloudinaryService } from '../cloudinary/cloudinary.service';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import {
  PERMISSION_CATALOG,
  ROLE_DEFAULT_PERMISSIONS,
  resolveUserPermissions,
} from '../../common/permissions';
import { UserRole } from './entities/user.entity';
import { isTrialActive } from './rules';
import { renderWorkshopPublicPage } from './workshop-page.template';

@Controller('users')
export class UsersController {
  constructor(
    private readonly usersService: UsersService,
    private readonly cloudinaryService: CloudinaryService,
  ) {}

  @UseGuards(AuthGuard('jwt'))
  @Get('profile')
  async getProfile(@Request() req) {
    if (!req.user || !req.user.id) {
      throw new UnauthorizedException('Invalid token payload');
    }
    const user = await this.usersService.findById(req.user.id);
    const settings = await this.usersService.getSettings();
    const { password: _, ...userWithoutPassword } = user;
    return {
      ...userWithoutPassword,
      effectivePermissions: resolveUserPermissions(user.role, user.permissions),
      ...(await this.usersService.searchCredits(user.id)),
      trialActiveNow: isTrialActive(user.trialEndsAt, settings),
      shopOpenHour: settings.shopOpenHour,
      shopCloseHour: settings.shopCloseHour,
    };
  }

  @UseGuards(AuthGuard('jwt'))
  @Get('points/history')
  async getPointsHistory(@Request() req) {
    return this.usersService.getPointsHistory(req.user.id);
  }

  @UseGuards(AuthGuard('jwt'))
  @Post('fcm-token')
  async updateFcmToken(@Request() req, @Body('fcmToken') fcmToken: string) {
    if (!req.user || !req.user.id) {
      throw new UnauthorizedException('Invalid token payload');
    }
    await this.usersService.updateFcmToken(req.user.id, fcmToken);
    return { success: true, message: 'FCM token updated successfully' };
  }

  // App Store 5.1.1(v) / Google Play: users must be able to delete their own account in the app.
  @UseGuards(AuthGuard('jwt'))
  @Delete('me')
  async deleteMe(@Request() req) {
    if (req.user.role === UserRole.ADMIN) {
      throw new BadRequestException('Cannot delete your own account');
    }
    return this.usersService.deleteUserPermanently(req.user.id);
  }

  @UseGuards(AuthGuard('jwt'))
  @Patch('profile')
  async updateProfile(@Request() req, @Body() updateData: any) {
    if (!req.user || !req.user.id) {
      throw new UnauthorizedException('Invalid token payload');
    }
    const user = await this.usersService.updateProfile(req.user.id, updateData);
    const { password: _, ...userWithoutPassword } = user;
    return userWithoutPassword;
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @Roles(UserRole.ADMIN)
  @Post('points/add')
  async addPoints(@Request() req, @Body('amount') amount: number) {
    if (!req.user || !req.user.id) {
      throw new UnauthorizedException('Invalid token payload');
    }
    if (amount === undefined || amount <= 0) {
      throw new BadRequestException('Valid amount is required');
    }
    const user = await this.usersService.addPoints(req.user.id, amount);
    const { password: _, ...userWithoutPassword } = user;
    return userWithoutPassword;
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('users', 'staff', 'permissions', 'reports', 'requests')
  @Get('admin/users')
  async getAllUsers(
    @Request() req,
    @Query('page') page: string = '1',
    @Query('limit') limit: string = '10',
    @Query('search') search?: string,
    @Query('role') role?: UserRole,
  ) {
    // Users who ONLY have 'requests' permission (e.g. mandoub/staff) may only query suppliers
    // for request targeting — never dump customers, admins, or other staff.
    const perms: string[] = req.user?.permissions || [];
    const hasDirectoryAccess =
      req.user?.role === UserRole.ADMIN ||
      perms.some((p) => ['users', 'staff', 'permissions', 'reports'].includes(p));
    if (!hasDirectoryAccess && role !== UserRole.SUPPLIER) {
      throw new ForbiddenException('You only have permission to look up suppliers');
    }

    const pageNum = parseInt(page, 10) || 1;
    const limitNum = parseInt(limit, 10) || 10;
    const { data, total } = await this.usersService.findPaginated(
      pageNum,
      limitNum,
      search,
      role,
    );
    return {
      total,
      page: pageNum,
      limit: limitNum,
      users: data.map((user) => {
        const { password, ...userWithoutPassword } = user;
        return {
          ...userWithoutPassword,
          effectivePermissions: resolveUserPermissions(user.role, user.permissions),
        };
      }),
    };
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('permissions')
  @Get('admin/permissions/catalog')
  getPermissionsCatalog() {
    return {
      catalog: PERMISSION_CATALOG,
      roleDefaults: ROLE_DEFAULT_PERMISSIONS,
    };
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('permissions')
  @Patch('admin/users/:id/permissions')
  async updateUserPermissions(
    @Param('id') id: string,
    @Body('permissions') permissions: string[] | null,
  ) {
    if (permissions !== null && !Array.isArray(permissions)) {
      throw new BadRequestException('permissions must be an array of strings or null');
    }
    const user = await this.usersService.updatePermissions(id, permissions);
    const { password, ...userWithoutPassword } = user;
    return {
      ...userWithoutPassword,
      effectivePermissions: resolveUserPermissions(user.role, user.permissions),
    };
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('overview', 'reports')
  @Get('admin/stats')
  async getStats(@Query('days') days?: string) {
    return this.usersService.getSystemStats(parseInt(days ?? '14', 10));
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('settings')
  @Get('admin/points-config')
  async getPointsConfig() {
    return this.usersService.getSettings();
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('settings')
  @Post('admin/points-config')
  async updatePointsConfig(@Body() body: Record<string, any>) {
    return this.usersService.updateSettings(body);
  }

  @Get('admin/custom-texts/public')
  async getPublicCustomTexts(@Query('lang') lang?: string) {
    return this.usersService.getCustomTexts(lang || 'ar');
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('texts')
  @Get('admin/custom-texts')
  async getCustomTexts(@Query('lang') lang?: string) {
    return this.usersService.getCustomTexts(lang || 'ar');
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('texts')
  @Post('admin/custom-texts')
  async updateCustomTexts(
    @Body('texts') texts: Record<string, any>,
    @Query('lang') lang?: string,
  ) {
    return this.usersService.updateCustomTexts(texts, lang || 'ar');
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('texts')
  @Post('admin/custom-texts/reset')
  async resetCustomTexts(@Query('lang') lang?: string) {
    return this.usersService.resetCustomTexts(lang || 'ar');
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('users')
  @Post('admin/users/:id/points')
  async updatePoints(@Param('id') id: string, @Body('points') points: number) {
    if (points === undefined || points < 0) {
      throw new BadRequestException('Points must be a positive number');
    }
    const user = await this.usersService.updatePoints(id, points);
    const { password, ...userWithoutPassword } = user;
    return userWithoutPassword;
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('users')
  @Get('admin/users/:id/points-history')
  async getUserPointsHistory(@Param('id') id: string) {
    return this.usersService.getPointsHistory(id);
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('staff')
  @Post('admin/users/create')
  async createAdminCreatedUser(@Body() body: any) {
    const { email, password, fullName, role } = body;
    if (!email || !password || !fullName || !role) {
      throw new BadRequestException(
        'Email, password, fullName, and role are required',
      );
    }
    if (role !== UserRole.MODERATOR && role !== UserRole.STAFF) {
      throw new BadRequestException('Role must be either moderator or staff');
    }
    const user = await this.usersService.createAdminCreatedUser(body);
    const { password: _, ...userWithoutPassword } = user;
    return {
      ...userWithoutPassword,
      effectivePermissions: resolveUserPermissions(user.role, user.permissions),
    };
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('matches', 'reports')
  @Get('admin/matches')
  async getMatches() {
    return this.usersService.getMatches();
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('users', 'staff')
  @Post('admin/users/:id/role')
  async updateRole(@Request() req, @Param('id') id: string, @Body('role') role: string) {
    if (!role) {
      throw new BadRequestException('Role is required');
    }
    const roleVal = role.toLowerCase().trim() as UserRole;
    if (
      roleVal !== UserRole.CUSTOMER &&
      roleVal !== UserRole.SUPPLIER &&
      roleVal !== UserRole.ADMIN &&
      roleVal !== UserRole.MODERATOR &&
      roleVal !== UserRole.STAFF
    ) {
      throw new BadRequestException('Invalid role specified');
    }
    if (roleVal === UserRole.ADMIN && req.user?.role !== UserRole.ADMIN) {
      throw new ForbiddenException('Only administrators can assign admin role');
    }
    const user = await this.usersService.updateRole(id, roleVal);
    const { password, ...userWithoutPassword } = user;
    return {
      ...userWithoutPassword,
      effectivePermissions: resolveUserPermissions(user.role, user.permissions),
    };
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('users', 'staff')
  @Post('admin/users/:id/password')
  async setPassword(@Param('id') id: string, @Body('password') password: string) {
    await this.usersService.setPassword(id, password);
    return { success: true };
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('users')
  @Post('admin/users/:id/plan')
  async updateUserPlan(
    @Param('id') id: string,
    @Body('planId') planId: string,
    @Body('status') status?: string,
  ) {
    if (!planId) {
      throw new BadRequestException('Plan ID is required');
    }
    const user = await this.usersService.updateUserPlan(id, planId, status);
    const { password, ...userWithoutPassword } = user;
    return userWithoutPassword;
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('users')
  @Patch('admin/users/:id/supplier-type')
  async updateSupplierType(
    @Param('id') id: string,
    @Body('supplierType') supplierType: string,
  ) {
    if (!supplierType) {
      throw new BadRequestException('Supplier type is required');
    }
    const user = await this.usersService.updateSupplierType(id, supplierType);
    const { password, ...userWithoutPassword } = user;
    return userWithoutPassword;
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('users')
  @Delete('admin/users/:id')
  async deleteUserPermanently(@Param('id') id: string, @Request() req: any) {
    const requesterId = req.user?.userId || req.user?.id;
    if (requesterId && requesterId === id) {
      throw new BadRequestException('Cannot delete your own account');
    }
    return this.usersService.deleteUserPermanently(id);
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @Roles(UserRole.ADMIN)
  @Delete('admin/matches/:id')
  async deleteMatch(@Param('id') id: string) {
    await this.usersService.deleteMatch(id);
    return { success: true, message: 'Match deleted successfully' };
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @Roles(UserRole.ADMIN)
  @Post('admin/matches/:id/assign')
  async assignMatch(
    @Param('id') id: string,
    @Body('moderatorId') moderatorId: string,
  ) {
    await this.usersService.assignMatch(id, moderatorId || null);
    return { success: true, message: 'Match verification assignment updated' };
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('matches')
  @Get('admin/moderators')
  async getModerators() {
    const mods = await this.usersService.getModerators();
    return mods.map((user) => {
      const { password, ...userWithoutPassword } = user;
      return userWithoutPassword;
    });
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('matches')
  @Get('moderator/matches')
  async getModeratorMatches(@Request() req) {
    return this.usersService.getMatchesForModerator(req.user.id);
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('matches')
  @Get('staff/matches')
  async getStaffMatches() {
    return this.usersService.getMatches();
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('users', 'staff')
  @Patch('admin/users/:id/active')
  async toggleActive(
    @Param('id') id: string,
    @Body('isActive') isActive: boolean,
  ) {
    if (isActive === undefined) {
      throw new BadRequestException('isActive must be boolean');
    }
    const user = await this.usersService.toggleUserActive(id, isActive);
    const { password, ...userWithoutPassword } = user;
    return userWithoutPassword;
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('notifications')
  @Get('admin/notifications')
  async getAdminNotifications(
    @Query('page') page?: string,
    @Query('limit') limit?: string,
  ) {
    if (page !== undefined || limit !== undefined) {
      const pageNum = page ? parseInt(page, 10) : 1;
      const limitNum = limit ? parseInt(limit, 10) : 10;
      return this.usersService.getAdminNotificationsPaginated(
        pageNum,
        limitNum,
      );
    }
    return this.usersService.getAdminNotifications();
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('notifications')
  @Post('admin/notifications/read-all')
  async markAllRead() {
    await this.usersService.markAllAdminNotificationsRead();
    return { success: true };
  }

  @UseGuards(AuthGuard('jwt'))
  @Post('supplier-documents')
  @UseInterceptors(FilesInterceptor('documents', 3, { limits: { fileSize: 10 * 1024 * 1024 } }))
  async uploadSupplierDocuments(
    @Request() req,
    @UploadedFiles() files: Array<Express.Multer.File>,
    @Body('verificationDocuments') bodyDocs?: string[],
  ) {
    if (!req.user || !req.user.id) {
      throw new UnauthorizedException('Invalid token payload');
    }

    let documentUrls: string[] = [];

    if (bodyDocs && Array.isArray(bodyDocs) && bodyDocs.length > 0) {
      documentUrls = bodyDocs;
    } else if (files && files.length > 0) {
      for (const file of files) {
        try {
          const result = await this.cloudinaryService.uploadFile(file);
          documentUrls.push(result.secure_url);
        } catch (error) {
          console.warn('Cloudinary upload failed/unconfigured, using local file storage fallback:', error?.message || error);
          const localUrl = await this.cloudinaryService.saveFileLocally(file);
          documentUrls.push(localUrl);
        }
      }
    } else {
      throw new BadRequestException('At least one document file or URL is required');
    }

    const user = await this.usersService.uploadSupplierDocuments(req.user.id, documentUrls);
    const { password, ...userWithoutPassword } = user;
    return userWithoutPassword;
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('verify_suppliers')
  @Get('admin/pending-suppliers')
  async getPendingSuppliers() {
    const suppliers = await this.usersService.getPendingSuppliers();
    return suppliers.map((user) => {
      const { password, ...userWithoutPassword } = user;
      return userWithoutPassword;
    });
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('verify_suppliers')
  @Get('pending-suppliers')
  async getPendingSuppliersAlias() {
    return this.getPendingSuppliers();
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('verify_suppliers')
  @Patch('admin/approve-supplier/:id')
  async approveSupplier(@Param('id') id: string) {
    const user = await this.usersService.approveSupplier(id);
    const { password, ...userWithoutPassword } = user;
    return userWithoutPassword;
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('verify_suppliers')
  @Patch('approve-supplier/:id')
  async approveSupplierAlias(@Param('id') id: string) {
    return this.approveSupplier(id);
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('verify_suppliers')
  @Patch('admin/reject-supplier/:id')
  async rejectSupplier(@Param('id') id: string) {
    const user = await this.usersService.rejectSupplier(id);
    const { password, ...userWithoutPassword } = user;
    return userWithoutPassword;
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('verify_suppliers')
  @Patch('reject-supplier/:id')
  async rejectSupplierAlias(@Param('id') id: string) {
    return this.rejectSupplier(id);
  }

  // ---- Workshop Public Share Page & Messages Inbox ----

  @Get('workshops')
  async listPublicWorkshops(
    @Query('search') search?: string,
    @Query('region') region?: string,
    @Query('city') city?: string,
    @Query('specialization') specialization?: string,
  ) {
    return this.usersService.listPublicWorkshops({
      search,
      region,
      city,
      specialization,
    });
  }

  @Get('scrapyards')
  async listPublicScrapyards() {
    return this.usersService.listPublicScrapyards();
  }

  @Get('workshop/:id/public')
  async getPublicWorkshop(@Param('id') id: string) {
    return this.usersService.getPublicWorkshopProfile(id);
  }

  @Post('workshop/:id/messages')
  async sendWorkshopMessage(
    @Param('id') id: string,
    @Body() body: { senderName?: string; senderPhone?: string; message?: string },
  ) {
    return this.usersService.createWorkshopMessage(id, body);
  }

  private getRequesterId(req: any): string {
    const id = req.user?.id || req.user?.userId;
    if (!id) {
      throw new UnauthorizedException('Invalid token payload');
    }
    return id;
  }

  @UseGuards(AuthGuard('jwt'))
  @Get('workshop/messages')
  async getMyWorkshopMessages(@Request() req: any) {
    return this.usersService.getWorkshopMessages(this.getRequesterId(req));
  }

  @UseGuards(AuthGuard('jwt'))
  @Patch('workshop/messages/:msgId/read')
  async markWorkshopMessageRead(@Request() req: any, @Param('msgId') msgId: string) {
    return this.usersService.markWorkshopMessageRead(this.getRequesterId(req), msgId);
  }

  @UseGuards(AuthGuard('jwt'))
  @Patch('workshop/messages/:msgId/reply')
  async replyWorkshopMessage(
    @Request() req: any,
    @Param('msgId') msgId: string,
    @Body('reply') reply: string,
  ) {
    return this.usersService.replyWorkshopMessage(this.getRequesterId(req), msgId, reply);
  }

  @UseGuards(AuthGuard('jwt'))
  @Delete('workshop/messages/:msgId')
  async deleteWorkshopMessage(@Request() req: any, @Param('msgId') msgId: string) {
    return this.usersService.deleteWorkshopMessage(this.getRequesterId(req), msgId);
  }

  @Get('workshop/:id/page')
  async getPublicWorkshopPage(@Param('id') id: string, @Res() res: any) {
    const workshop = await this.usersService.getPublicWorkshopProfile(id);
    res.setHeader('Content-Type', 'text/html; charset=utf-8');
    return res.send(renderWorkshopPublicPage(workshop));
  }
}
