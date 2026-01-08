# Go Router Implementation

This document explains the routing setup using `go_router` in the FinTrack application.

## Overview

The app uses `go_router` for declarative routing, which provides:
- Type-safe navigation
- Deep linking support
- Better error handling
- URL-based navigation (useful for web)
- Easier testing

## File Structure

```
lib/
├── core/
│   └── router/
│       └── app_router.dart    # Main router configuration
├── main.dart                   # App entry point with router setup
└── features/
    └── [feature]/
        └── presentation/
            └── screens/        # Feature screens
```

## Router Configuration

The router is configured in `lib/core/router/app_router.dart` with the following routes:

| Route | Name | Screen | Status |
|-------|------|--------|--------|
| `/` | dashboard | DashboardScreen | ✅ Implemented |
| `/projects` | projects | ProjectListScreen | ✅ Implemented |
| `/accounts` | accounts | PlaceholderScreen | 🚧 Placeholder |
| `/expenses` | expenses | PlaceholderScreen | 🚧 Placeholder |
| `/loans` | loans | PlaceholderScreen | 🚧 Placeholder |
| `/budgets` | budgets | PlaceholderScreen | 🚧 Placeholder |
| `/reports` | reports | PlaceholderScreen | 🚧 Placeholder |

## Navigation Methods

### 1. Go (Replace Current Route)
```dart
import 'package:go_router/go_router.dart';

// Navigate to a route (replaces current route in history)
context.go('/projects');
```

### 2. Push (Add to Navigation Stack)
```dart
// Push a new route onto the stack
context.push('/projects');
```

### 3. Named Routes
```dart
// Using named routes
context.goNamed('projects');
context.pushNamed('projects');
```

### 4. Pop (Go Back)
```dart
// Go back to previous route
context.pop();
```

### 5. With Parameters
```dart
// Define route with parameters
GoRoute(
  path: '/project/:id',
  name: 'project-detail',
  builder: (context, state) {
    final id = state.pathParameters['id']!;
    return ProjectDetailScreen(projectId: id);
  },
),

// Navigate with parameters
context.go('/project/123');
context.goNamed('project-detail', pathParameters: {'id': '123'});
```

### 6. With Query Parameters
```dart
// Navigate with query parameters
context.go('/projects?filter=active');

// Access query parameters
final filter = state.uri.queryParameters['filter'];
```

## Adding New Routes

To add a new route:

1. **Add the route to `app_router.dart`:**
```dart
GoRoute(
  path: '/transactions',
  name: 'transactions',
  builder: (context, state) => const TransactionListScreen(),
),
```

2. **Navigate to the route:**
```dart
context.go('/transactions');
// or
context.goNamed('transactions');
```

## Nested Routes

For nested navigation (e.g., tabs within a screen):

```dart
GoRoute(
  path: '/projects',
  name: 'projects',
  builder: (context, state) => const ProjectListScreen(),
  routes: [
    GoRoute(
      path: ':id',
      name: 'project-detail',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return ProjectDetailScreen(projectId: id);
      },
      routes: [
        GoRoute(
          path: 'edit',
          name: 'project-edit',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return ProjectEditScreen(projectId: id);
          },
        ),
      ],
    ),
  ],
),
```

Navigation:
```dart
context.go('/projects/123');           // Project detail
context.go('/projects/123/edit');      // Edit project
```

## Error Handling

The router includes a custom error page that:
- Shows a user-friendly error message
- Displays the attempted URL
- Provides a button to return to the dashboard

## Redirection & Guards

To add authentication or other guards:

```dart
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    // Example: Check authentication
    final isAuthenticated = false; // Get from auth provider
    final isAuthRoute = state.matchedLocation == '/login';
    
    if (!isAuthenticated && !isAuthRoute) {
      return '/login';
    }
    
    if (isAuthenticated && isAuthRoute) {
      return '/';
    }
    
    return null; // No redirect needed
  },
  routes: [
    // ... routes
  ],
);
```

## Integration with Riverpod

For state-aware routing with Riverpod:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      // Access Riverpod providers here
      final authState = ref.read(authProvider);
      // ... redirect logic
    },
    routes: [
      // ... routes
    ],
  );
});

// In main.dart
class FinTrackApp extends ConsumerWidget {
  const FinTrackApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    
    return MaterialApp.router(
      routerConfig: router,
      // ... other config
    );
  }
}
```

## Best Practices

1. **Use named routes** for better refactoring and type safety
2. **Keep routes organized** by feature in the router file
3. **Use `context.go()`** for replacing routes (like tab navigation)
4. **Use `context.push()`** for stacking routes (like detail pages)
5. **Add route guards** for authentication and authorization
6. **Use path parameters** for entity IDs (e.g., `/project/:id`)
7. **Use query parameters** for filters and optional data
8. **Handle errors gracefully** with custom error pages

## Migration from Navigator

Old way (Navigator):
```dart
Navigator.pushNamed(context, '/projects');
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => ProjectListScreen()),
);
Navigator.pop(context);
```

New way (GoRouter):
```dart
context.go('/projects');
context.push('/projects');
context.pop();
```

## Testing

Testing navigation with go_router:

```dart
testWidgets('navigates to projects screen', (tester) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/projects',
        builder: (context, state) => const ProjectListScreen(),
      ),
    ],
  );

  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
    ),
  );

  // Tap on projects card
  await tester.tap(find.text('Projects'));
  await tester.pumpAndSettle();

  // Verify navigation
  expect(find.byType(ProjectListScreen), findsOneWidget);
});
```

## Resources

- [go_router documentation](https://pub.dev/packages/go_router)
- [Flutter navigation guide](https://docs.flutter.dev/development/ui/navigation)
- [Declarative routing in Flutter](https://docs.flutter.dev/development/ui/navigation/deep-linking)
