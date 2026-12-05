import { Injectable, Logger, UnauthorizedException } from '@nestjs/common';
import { PassportStrategy } from '@nestjs/passport';
import { ExtractJwt, Strategy } from 'passport-jwt';
import { ConfigService } from '@nestjs/config';
import { UsersService } from '../../users/users.service';
import { resolveUserPermissions } from '../../../common/permissions';

@Injectable()
export class JwtStrategy extends PassportStrategy(Strategy) {
  private readonly logger = new Logger(JwtStrategy.name);

  constructor(
    configService: ConfigService,
    private readonly usersService: UsersService,
  ) {
    super({
      jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
      ignoreExpiration: false,
      secretOrKey: configService.get<string>('JWT_SECRET') || 'secret',
    });
    if (!configService.get<string>('JWT_SECRET') && process.env.NODE_ENV === 'production') {
      this.logger.error(
        'JWT_SECRET is not set: tokens are signed with the public fallback "secret", so anyone can forge a login. Set JWT_SECRET to a long random value.',
      );
    }
  }

  // The token only proves who signed it. The account must still exist and be active, and the role
  // comes from the database: a deleted user or a token from another database gets 401, not a crash
  // later on, and a token claiming "admin" can't grant admin by itself.
  async validate(payload: any) {
    const user = await this.usersService.findById(payload?.sub).catch(() => null);
    if (!user || user.isActive === false) throw new UnauthorizedException('Session is no longer valid');
    return {
      id: user.id,
      email: user.email,
      role: user.role,
      permissions: resolveUserPermissions(user.role, user.permissions),
    };
  }
}
