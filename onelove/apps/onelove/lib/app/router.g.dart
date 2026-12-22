// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Extra routes under /dev. Empty in prod; main_dev.dart fills it.

@ProviderFor(devRoutes)
final devRoutesProvider = DevRoutesProvider._();

/// Extra routes under /dev. Empty in prod; main_dev.dart fills it.

final class DevRoutesProvider extends $FunctionalProvider<List<RouteBase>, List<RouteBase>, List<RouteBase>>
    with $Provider<List<RouteBase>> {
  /// Extra routes under /dev. Empty in prod; main_dev.dart fills it.
  DevRoutesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'devRoutesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$devRoutesHash();

  @$internal
  @override
  $ProviderElement<List<RouteBase>> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  List<RouteBase> create(Ref ref) {
    return devRoutes(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<RouteBase> value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<List<RouteBase>>(value));
  }
}

String _$devRoutesHash() => r'3144651343d1cdad34d8712a16a0cc012185e8ae';

@ProviderFor(router)
final routerProvider = RouterProvider._();

final class RouterProvider extends $FunctionalProvider<GoRouter, GoRouter, GoRouter> with $Provider<GoRouter> {
  RouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routerHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return router(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<GoRouter>(value));
  }
}

String _$routerHash() => r'a821b0c3c01b6304f9570fb7dfbda78d5263cbdb';
