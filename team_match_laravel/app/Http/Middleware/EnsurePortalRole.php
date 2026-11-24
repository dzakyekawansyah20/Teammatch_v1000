<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsurePortalRole
{
    public function handle(Request $request, Closure $next, string $role): Response
    {
        $destination = $request->user()?->portalRouteName();

        if ($destination === null) {
            abort(403);
        }

        $requiredRoute = match ($role) {
            'admin' => 'admin.portal',
            'student' => 'student.portal',
            default => abort(403),
        };

        if ($destination !== $requiredRoute) {
            return redirect()->route($destination);
        }

        $response = $next($request);
        $response->headers->set('Cache-Control', 'no-cache, no-store, max-age=0, must-revalidate');
        $response->headers->set('Pragma', 'no-cache');
        $response->headers->set('Expires', 'Sat, 01 Jan 2000 00:00:00 GMT');

        return $response;
    }
}
