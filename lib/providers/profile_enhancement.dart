import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/database/database.dart';
import 'package:fl_clash/models/models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'database.dart';

part 'generated/profile_enhancement.g.dart';

Future<ProfileEnhancement> Function(Database) _enhancementReader(
  int profileId,
) =>
    (db) async =>
        await db.profileEnhancementsDao.getByProfile(profileId) ??
        ProfileEnhancement(profileId: profileId);

@riverpod
class Enhancement extends _$Enhancement
    with AsyncNotifierMixin, OptimisticMixin {
  @override
  ProfileEnhancement get value =>
      state.value ?? ProfileEnhancement(profileId: profileId);

  @override
  Stream<ProfileEnhancement> build(int profileId) {
    final read = _enhancementReader(profileId);
    return settled(
      database.watchApart([database.profileEnhancements], read),
      () => database.readApart(read),
    );
  }

  Future<void> save(ProfileEnhancement next) {
    return optimisticAsync(
      next,
      () => database.profileEnhancementsDao.put(next),
    );
  }

  Future<void> updateState(
    ProfileEnhancement Function(ProfileEnhancement current) transform,
  ) {
    return save(transform(value));
  }

  Future<void> reset() {
    final empty = ProfileEnhancement(profileId: profileId);
    return optimisticAsync(
      empty,
      () => database.profileEnhancementsDao.removeByProfile(profileId),
    );
  }
}

Future<List<ProxyChain>> Function(Database) _proxyChainsReader(int profileId) =>
    (db) => db.profileProxyChainsDao.query(profileId).get();

@riverpod
class ProxyChains extends _$ProxyChains
    with AsyncNotifierMixin, OptimisticMixin {
  @override
  List<ProxyChain> get value => state.value ?? const [];

  @override
  Stream<List<ProxyChain>> build(int profileId) {
    final read = _proxyChainsReader(profileId);
    return settled(
      database.watchApart([database.profileProxyChains], read),
      () => database.readApart(read),
    );
  }

  @override
  bool updateShouldNotify(
    AsyncValue<List<ProxyChain>> previous,
    AsyncValue<List<ProxyChain>> next,
  ) {
    return !proxyChainsEquality.equals(previous.value, next.value);
  }

  Future<void> put(ProxyChain chain) {
    final previous = value;
    final index = previous.indexWhere((item) => item.id == chain.id);
    final next = List<ProxyChain>.from(previous);
    final ProxyChain nextChain;
    if (index != -1) {
      nextChain = chain.copyWith(order: chain.order ?? previous[index].order);
      next[index] = nextChain;
    } else {
      final lastOrder = previous.map((item) => item.order).nonNulls.lastOrNull;
      nextChain = chain.copyWith(
        order: indexing.generateKeyBetween(lastOrder, null),
      );
      next.add(nextChain);
    }
    return optimisticAsync(
      next,
      () => database.profileProxyChainsDao.put(nextChain),
    );
  }

  Future<void> del(int id) {
    return optimisticAsync(
      value.where((item) => item.id != id).toList(),
      () => database.profileProxyChainsDao.removeById(id),
    );
  }

  Future<void> delAll(Iterable<int> ids) {
    final idSet = ids.toSet();
    return optimisticAsync(
      value.where((item) => !idSet.contains(item.id)).toList(),
      () => database.profileProxyChainsDao.delAll(idSet),
    );
  }

  Future<void> order(int oldIndex, int newIndex) {
    final item = value[oldIndex];
    final nextItems = value.copyAndReorder(oldIndex, newIndex);
    final newOrder = indexing.generateKeyBetween(
      nextItems.safeGet(newIndex - 1)?.order,
      nextItems.safeGet(newIndex + 1)?.order,
    )!;
    nextItems[newIndex] = item.copyWith(order: newOrder);
    return optimisticAsync(
      nextItems,
      () => database.profileProxyChainsDao.put(item, order: newOrder),
    );
  }
}
