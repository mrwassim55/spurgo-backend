import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Body,
  Param,
  Query,
  UseGuards,
  Request,
  Header,
  Headers,
  HttpCode,
} from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { RolesGuard } from '../../common/guards/roles.guard';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { PaymentsService } from './payments.service';
import type { GatewaySettingsInput } from './payments.service';

@Controller('payments')
export class PaymentsController {
  constructor(private readonly paymentsService: PaymentsService) {}

  @Get('plans')
  async getActivePlans() {
    return this.paymentsService.getActivePlans();
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('plans')
  @Get('admin/plans')
  async getAllPlansForAdmin() {
    return this.paymentsService.getAllPlansForAdmin();
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('plans')
  @Post('admin/plans')
  async createPlan(@Body() body: any) {
    return this.paymentsService.createPlan(body);
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('plans')
  @Patch('admin/plans/:id')
  async updatePlan(@Param('id') id: string, @Body() body: any) {
    return this.paymentsService.updatePlan(id, body);
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('plans')
  @Delete('admin/plans/:id')
  async deletePlan(@Param('id') id: string) {
    return this.paymentsService.deletePlan(id);
  }

  private originOf(req: any): string {
    const proto = String(req.get?.('x-forwarded-proto') || req.protocol || 'https').split(',')[0].trim();
    const host = String(req.get?.('x-forwarded-host') || req.get?.('host') || '').split(',')[0].trim();
    return `${proto}://${host}`;
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('payment_gateway')
  @Get('admin/gateway')
  getGatewaySettings(@Request() req: any) {
    return this.paymentsService.getGatewaySettingsView(this.originOf(req));
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('payment_gateway')
  @Post('admin/gateway')
  saveGatewaySettings(@Request() req: any, @Body() body: GatewaySettingsInput) {
    return this.paymentsService.saveGatewaySettings(body, this.originOf(req));
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('payment_gateway')
  @HttpCode(200)
  @Post('admin/gateway/test')
  testGateway() {
    return this.paymentsService.testGatewayConnection();
  }

  @UseGuards(AuthGuard('jwt'), RolesGuard)
  @RequirePermissions('payments')
  @Get('admin/transactions')
  async getTransactions(@Query('status') status?: string, @Query('page') page = '1', @Query('limit') limit = '20') {
    return this.paymentsService.getTransactionsForAdmin(status, parseInt(page, 10) || 1, parseInt(limit, 10) || 20);
  }

  @UseGuards(AuthGuard('jwt'))
  @Post('initiate')
  async initiatePayment(
    @Request() req: any,
    @Body('planId') planId: string,
    @Body('phone') phone?: string,
    @Body('paymentMethod') paymentMethod?: string,
  ) {
    return this.paymentsService.initiatePayment(
      req.user.id,
      planId,
      phone,
      paymentMethod,
      this.originOf(req), // used when APP_BACKEND_URL is not set
    );
  }

  @UseGuards(AuthGuard('jwt'))
  @Post('verify/:customRef')
  async verifyPayment(
    @Request() req: any,
    @Param('customRef') customRef: string,
    @Body() body?: { otp?: string; identityCard?: string; phone?: string },
  ) {
    return this.paymentsService.verifyTransaction(customRef, req.user.id, body);
  }

  @HttpCode(200)
  @Post('webhook')
  async handleWebhook(@Body() body: any) {
    return this.paymentsService.handleWebhook(body);
  }

  @HttpCode(200)
  @Post('tlync/webhook')
  async handleTlyncWebhook(@Body() body: any) {
    return this.paymentsService.handleWebhook(body);
  }

  @HttpCode(200)
  @Post('ezone/webhook')
  async handleEzoneWebhook(
    @Request() req: any,
    @Body() body: any,
    @Headers('x-signature') signature?: string,
  ) {
    return this.paymentsService.handleEzoneWebhook(body, signature, req?.rawBody);
  }

  @Get('edfaly/checkout/:customRef')
  @Header('Content-Type', 'text/html')
  async renderEdfalyCheckout(
    @Param('customRef') customRef: string,
    @Query('phone') phone?: string,
  ) {
    return this.paymentsService.renderEdfalyHostedPage(customRef, phone);
  }

  @HttpCode(200)
  @Post('edfaly/process')
  @Header('Content-Type', 'text/html')
  async processEdfalyForm(@Body() body: any) {
    return this.paymentsService.processEdfalyForm(body);
  }

  @Get('redirect')
  @Header('Content-Type', 'text/html')
  async handleRedirect(@Query('customRef') customRef: string) {
    return this.paymentsService.renderRedirect(customRef);
  }

  @UseGuards(AuthGuard('jwt'))
  @Get('status/:customRef')
  async getStatus(@Request() req: any, @Param('customRef') customRef: string) {
    return this.paymentsService.getTransactionStatus(customRef, req.user.id);
  }
}
