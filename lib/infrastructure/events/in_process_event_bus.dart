import '../../domain/domain.dart';

/// Synchronous, in-process [DomainEventBus]. Handlers run sequentially in
/// subscription order inside the publisher's UnitOfWork; the first handler
/// error stops dispatch and propagates (causing a rollback).
final class InProcessEventBus implements DomainEventBus {
	final List<Future<void> Function(DomainEvent event)> _dispatchers =
		<Future<void> Function(DomainEvent event)>[];

	@override
	void subscribe<E extends DomainEvent>(EventHandler<E> handler) {
		_dispatchers.add((event) async {
			if (event is E) {
				await handler.handle(event);
			}
		});
	}

	@override
	Future<void> publishAll(List<DomainEvent> events) async {
		for (final event in events) {
			for (final dispatch in _dispatchers) {
				await dispatch(event);
			}
		}
	}
}
