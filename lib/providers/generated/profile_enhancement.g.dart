// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../profile_enhancement.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(Enhancement)
final enhancementProvider = EnhancementFamily._();

final class EnhancementProvider
    extends $StreamNotifierProvider<Enhancement, ProfileEnhancement> {
  EnhancementProvider._({
    required EnhancementFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'enhancementProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$enhancementHash();

  @override
  String toString() {
    return r'enhancementProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  Enhancement create() => Enhancement();

  @override
  bool operator ==(Object other) {
    return other is EnhancementProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$enhancementHash() => r'731aa645842c3f43c0ba3eb2cf4cdfe5aaf993f9';

final class EnhancementFamily extends $Family
    with
        $ClassFamilyOverride<
          Enhancement,
          AsyncValue<ProfileEnhancement>,
          ProfileEnhancement,
          Stream<ProfileEnhancement>,
          int
        > {
  EnhancementFamily._()
    : super(
        retry: null,
        name: r'enhancementProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  EnhancementProvider call(int profileId) =>
      EnhancementProvider._(argument: profileId, from: this);

  @override
  String toString() => r'enhancementProvider';
}

abstract class _$Enhancement extends $StreamNotifier<ProfileEnhancement> {
  late final _$args = ref.$arg as int;
  int get profileId => _$args;

  Stream<ProfileEnhancement> build(int profileId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<ProfileEnhancement>, ProfileEnhancement>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ProfileEnhancement>, ProfileEnhancement>,
              AsyncValue<ProfileEnhancement>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

@ProviderFor(ProxyChains)
final proxyChainsProvider = ProxyChainsFamily._();

final class ProxyChainsProvider
    extends $StreamNotifierProvider<ProxyChains, List<ProxyChain>> {
  ProxyChainsProvider._({
    required ProxyChainsFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'proxyChainsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$proxyChainsHash();

  @override
  String toString() {
    return r'proxyChainsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ProxyChains create() => ProxyChains();

  @override
  bool operator ==(Object other) {
    return other is ProxyChainsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$proxyChainsHash() => r'32b5e54070b6ed68e6721adfed5eca39b924f63d';

final class ProxyChainsFamily extends $Family
    with
        $ClassFamilyOverride<
          ProxyChains,
          AsyncValue<List<ProxyChain>>,
          List<ProxyChain>,
          Stream<List<ProxyChain>>,
          int
        > {
  ProxyChainsFamily._()
    : super(
        retry: null,
        name: r'proxyChainsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ProxyChainsProvider call(int profileId) =>
      ProxyChainsProvider._(argument: profileId, from: this);

  @override
  String toString() => r'proxyChainsProvider';
}

abstract class _$ProxyChains extends $StreamNotifier<List<ProxyChain>> {
  late final _$args = ref.$arg as int;
  int get profileId => _$args;

  Stream<List<ProxyChain>> build(int profileId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<ProxyChain>>, List<ProxyChain>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<ProxyChain>>, List<ProxyChain>>,
              AsyncValue<List<ProxyChain>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
