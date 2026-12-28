part of 'database.dart';

@DataClassName('RawProxyChain')
@TableIndex(
  name: 'idx_proxy_chains_profile_order',
  columns: {#profileId, #order},
)
class ProfileProxyChains extends Table {
  @override
  String get tableName => 'profile_proxy_chains';

  IntColumn get id => integer()();

  IntColumn get profileId =>
      integer().references(Profiles, #id, onDelete: KeyAction.cascade)();

  TextColumn get targetGroup => text()();

  TextColumn get name => text()();

  TextColumn get hops => text()
      .map(const ChainHopListConverter())
      .withDefault(const Constant('[]'))();

  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  BoolColumn get pinGroupAsSelect =>
      boolean().withDefault(const Constant(true))();

  TextColumn get previousSelection => text().nullable()();

  TextColumn get order => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftAccessor(tables: [ProfileProxyChains])
class ProfileProxyChainsDao extends DatabaseAccessor<Database>
    with _$ProfileProxyChainsDaoMixin {
  ProfileProxyChainsDao(super.attachedDatabase);

  Selectable<ProxyChain> query(int profileId) {
    return profileProxyChains.readable(
      (row) => row.toProxyChain(),
      where: (t) => t.profileId.equals(profileId),
      orderBy: [
        (t) => OrderingTerm(expression: t.order, nulls: NullsOrder.last),
      ],
    );
  }

  Selectable<ProxyChain> queryAll() {
    return profileProxyChains.readable(
      (row) => row.toProxyChain(),
      orderBy: [
        (t) => OrderingTerm(expression: t.order, nulls: NullsOrder.last),
      ],
    );
  }

  Future<int> put(ProxyChain chain, {String? order}) {
    return profileProxyChains.put(chain.toCompanion(order));
  }

  Future<int> removeById(int id) {
    return profileProxyChains.remove((t) => t.id.equals(id));
  }

  Future<void> delAll(Iterable<int> ids) {
    return batch((b) {
      profileProxyChains.deleteInChunks(b, ids, (t, chunk) => t.id.isIn(chunk));
    });
  }

  void setAllWithBatch(Batch batch, Iterable<ProxyChain> items) {
    final keys = indexing.generateNKeys(items.length);
    profileProxyChains.setAll(
      batch,
      items.mapIndexed((index, item) => item.toCompanion(keys[index])),
      deleteFilter: (_) => const Constant(true),
      preDelete: true,
    );
  }

  void putAllWithBatch(Batch batch, Iterable<ProxyChain> items) {
    final keys = indexing.generateNKeys(items.length);
    batch.insertAllOnConflictUpdate(
      profileProxyChains,
      items.mapIndexed((index, item) => item.toCompanion(keys[index])),
    );
  }

  Future<void> renameProxyAndPut(CustomProxy proxy, String oldName) async {
    final allChains = await queryAll().get();
    for (final chain in allChains) {
      if (!chain.hops.any(
        (hop) => hop.kind == ChainHopKind.node && hop.name == oldName,
      )) {
        continue;
      }
      await put(
        chain.copyWith(
          hops: [
            for (final hop in chain.hops)
              hop.kind == ChainHopKind.node && hop.name == oldName
                  ? hop.copyWith(name: proxy.name)
                  : hop,
          ],
        ),
      );
    }
    await attachedDatabase.customProxies.put(proxy.toCompanion());
  }
}

extension CustomProxyChainRenameExt on Database {
  Future<void> putRenamedProxy(CustomProxy proxy, String oldName) =>
      profileProxyChainsDao.renameProxyAndPut(proxy, oldName);
}

extension RawProxyChainExt on RawProxyChain {
  ProxyChain toProxyChain() {
    return ProxyChain(
      id: id,
      profileId: profileId,
      targetGroup: targetGroup,
      name: name,
      hops: hops,
      enabled: enabled,
      pinGroupAsSelect: pinGroupAsSelect,
      previousSelection: previousSelection,
      order: order,
    );
  }
}

extension ProfileProxyChainsCompanionExt on ProxyChain {
  ProfileProxyChainsCompanion toCompanion([String? order]) {
    return ProfileProxyChainsCompanion.insert(
      id: Value(id),
      profileId: profileId,
      targetGroup: targetGroup,
      name: name,
      hops: Value(hops),
      enabled: Value(enabled),
      pinGroupAsSelect: Value(pinGroupAsSelect),
      previousSelection: Value(previousSelection),
      order: Value(order ?? this.order),
    );
  }
}
