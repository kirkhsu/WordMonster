import 'domain_event.dart';

/// Reacts to one type of domain event.
abstract interface class EventHandler<E extends DomainEvent> {
	Future<void> handle(E event);
}

/// Synchronous in-process dispatcher. Publishing happens inside the caller's
/// UnitOfWork, so a failing handler rolls back the whole operation.
abstract interface class DomainEventBus {
	void subscribe<E extends DomainEvent>(EventHandler<E> handler);

	/// Delivers events in order to every matching handler, sequentially.
	/// Handler errors propagate to the caller.
	Future<void> publishAll(List<DomainEvent> events);
}
