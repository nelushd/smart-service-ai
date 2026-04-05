from dataclasses import dataclass

from .ai_engine import AIPredictor, OptionalLLM


@dataclass
class AgentDecision:
    category: str
    priority: str
    confidence: str
    summary: str
    suggested_resolution: str
    actions: list[str]


class ServiceAgent:
    def __init__(self, predictor: AIPredictor, llm: OptionalLLM):
        self.predictor = predictor
        self.llm = llm

    def analyze(self, title: str, description: str, category: str = "AUTO", priority: str = "AUTO") -> AgentDecision:
        result = self.predictor.predict(title, description)
        final_category = result.category if category == "AUTO" else category
        final_priority = result.priority if priority == "AUTO" else priority

        actions = [
            "Analyze issue context",
            f"Set category to {final_category}",
            f"Set priority to {final_priority}",
        ]

        if final_priority == "CRITICAL":
            actions.append("Trigger immediate critical alert")
        else:
            actions.append("Queue for normal triage")

        llm_resolution = self.llm.generate_resolution(
            title=title,
            description=description,
            category=final_category,
            priority=final_priority,
        )
        suggested_resolution = llm_resolution or result.suggested_resolution
        actions.append("Provide resolution recommendation")

        return AgentDecision(
            category=final_category,
            priority=final_priority,
            confidence=result.confidence,
            summary=result.summary,
            suggested_resolution=suggested_resolution,
            actions=actions,
        )
