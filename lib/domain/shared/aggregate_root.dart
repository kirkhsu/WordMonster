import 'domain_event.dart';

/// Base class for aggregate roots that record domain events.
///
/// Events are buffered until the application layer pulls them, inside the
/// same unit of work that persists the aggregate (see OOD 2.6).
abstract class AggregateRoot {
	final List<DomainEvent> _pendingEvents = <DomainEvent>[];

	/// Records an event. Intended to be called by subclasses only
	/// (Dart has no `protected`; the domain layer avoids `package:meta`).
	void addEvent(DomainEvent event) => _pendingEvents.add(event);

	/// Returns all pending events and clears the buffer.
	List<DomainEvent> pullDomainEvents() {
		final events = List<DomainEvent>.unmodifiable(_pendingEvents);
		_pendingEvents.clear();
		return events;
	}
}
