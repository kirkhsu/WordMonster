/// Base type for facts that have happened in the domain.
abstract class DomainEvent {
	const DomainEvent({required this.occurredAt});

	final DateTime occurredAt;
}
