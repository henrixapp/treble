import queue
import threading
import uuid
import time
import logging

logger = logging.getLogger("queue")


class TopicBroadcaster:
    """
    Thread-safe pub-sub topic broadcaster.
    Supports subscribing/unsubscribing queues per topic channel (e.g. "scores", "status", "cv_debug").
    Publish operations use non-blocking queue puts to ensure main loops (e.g. CV loop) never block.
    """

    def __init__(self, default_maxsize: int = 100):
        self.default_maxsize = default_maxsize
        self._topics: dict[str, dict[str, queue.Queue]] = {}
        self._lock = threading.Lock()

    def subscribe(
        self,
        topic: str,
        subscriber_id: str | None = None,
        maxsize: int | None = None,
    ) -> tuple[str, queue.Queue]:
        if subscriber_id is None:
            subscriber_id = f"{uuid.uuid4().hex[:8]}_{int(time.time() * 1000)}"

        q_size = maxsize if maxsize is not None else self.default_maxsize
        q = queue.Queue(maxsize=q_size)

        with self._lock:
            if topic not in self._topics:
                self._topics[topic] = {}
            self._topics[topic][subscriber_id] = q

        logger.debug(f"Subscribed {subscriber_id} to topic '{topic}'")
        return subscriber_id, q

    def has_subscribers(self, topic: str) -> bool:
        """Returns True if at least one subscriber is currently registered for `topic`."""
        with self._lock:
            return bool(self._topics.get(topic))

    def unsubscribe(self, topic: str, subscriber_id: str):
        with self._lock:
            if topic in self._topics and subscriber_id in self._topics[topic]:
                del self._topics[topic][subscriber_id]
                if not self._topics[topic]:
                    del self._topics[topic]
                logger.debug(f"Unsubscribed {subscriber_id} from topic '{topic}'")

    def publish(self, topic: str, message):
        """
        Publish a message to all queues subscribed to `topic`.
        Non-blocking: if a subscriber's queue is full, the oldest message is dropped
        to make room, ensuring callers (e.g. CV thread) never block.
        """
        with self._lock:
            if topic not in self._topics:
                return
            subscribers = list(self._topics[topic].values())

        for q in subscribers:
            try:
                q.put_nowait(message)
            except queue.Full:
                try:
                    q.get_nowait()  # Drop oldest item
                except queue.Empty:
                    pass
                try:
                    q.put_nowait(message)
                except queue.Full:
                    logger.warning(
                        f"Failed to publish message to topic '{topic}' (queue full)"
                    )


class OneInputQueue:
    """Legacy queue wrapper backed by TopicBroadcaster for backward compatibility."""

    def __init__(self):
        self._broadcaster = TopicBroadcaster()
        self._topic = "default"

    def register(self, name):
        _, q = self._broadcaster.subscribe(self._topic, subscriber_id=name)
        return q

    def put(self, message):
        self._broadcaster.publish(self._topic, message)

    def remove(self, name):
        self._broadcaster.unsubscribe(self._topic, name)