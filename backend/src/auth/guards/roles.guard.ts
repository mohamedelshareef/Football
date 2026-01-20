import { Injectable, CanActivate, ExecutionContext } from '@nestjs/common';
import { Reflector } from '@nestjs/core';

@Injectable()
export class RolesGuard implements CanActivate {
  constructor(private reflector: Reflector) { }

  canActivate(context: ExecutionContext): boolean {
    const requiredRoles = this.reflector.getAllAndOverride<string[]>(
      'roles', // key explicitly or import ROLES_KEY
      [context.getHandler(), context.getClass()],
    );
    if (!requiredRoles) {
      return true; // No roles required
    }

    const request = context.switchToHttp().getRequest();
    const user = request.user;

    console.log(`[RolesGuard] Path: ${request.url}, User: ${user?.id}, Role: ${user?.role}, Required: ${requiredRoles}`);

    if (!user) return false;

    // Default "Admin" override for legacy/hardcoded support during transition
    if (user.role?.toLowerCase() === 'admin' || user.email === 'admin@match.com') {
      return true;
    }

    return requiredRoles.some((role) => user.role === role);
  }
}
