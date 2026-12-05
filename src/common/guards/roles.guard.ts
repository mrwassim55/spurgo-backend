import { Injectable, CanActivate, ExecutionContext } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { UserRole } from '../../modules/users/entities/user.entity';
import { PERMISSIONS_KEY } from '../decorators/permissions.decorator';
import { Permission, resolveUserPermissions } from '../permissions';

@Injectable()
export class RolesGuard implements CanActivate {
  constructor(private reflector: Reflector) {}

  canActivate(context: ExecutionContext): boolean {
    const requiredPermissions = this.reflector.getAllAndOverride<Permission[]>(
      PERMISSIONS_KEY,
      [context.getHandler(), context.getClass()],
    );

    const requiredRoles = this.reflector.getAllAndOverride<UserRole[]>(
      'roles',
      [context.getHandler(), context.getClass()],
    );

    if (!requiredPermissions && !requiredRoles) {
      return true;
    }

    const { user } = context.switchToHttp().getRequest();
    if (!user || !user.role) {
      return false;
    }

    // Admins always have full system access.
    if (requiredPermissions && requiredPermissions.length > 0) {
      if (user.role === UserRole.ADMIN) {
        return true;
      }
      const effective: Permission[] = Array.isArray(user.permissions)
        ? user.permissions
        : resolveUserPermissions(user.role, null);
      return requiredPermissions.some((perm) => effective.includes(perm));
    }

    if (requiredRoles) {
      return requiredRoles.some((role) => user.role === role);
    }

    return true;
  }
}
