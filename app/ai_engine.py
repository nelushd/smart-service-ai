import os
from dataclasses import dataclass
from typing import Optional

import numpy as np
from dotenv import load_dotenv
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import Pipeline

load_dotenv()


@dataclass
class AIResult:
    category: str
    priority: str
    confidence: str
    summary: str
    suggested_resolution: str


class AIPredictor:
    def __init__(self):
        self.category_model = self._train_category_model()
        self.priority_model = self._train_priority_model()

    def _train_category_model(self):
        samples = [
            ("wifi not working internet disconnected router issue", "NETWORK"),
            ("lan cable broken switch not responding", "NETWORK"),
            ("projector not turning on in lecture hall", "HARDWARE"),
            ("server disk failure hardware alarm", "HARDWARE"),
            ("software crash after update application error", "SOFTWARE"),
            ("exam portal login bug and timeout", "SOFTWARE"),
            ("air conditioning leaking water in lab", "FACILITIES"),
            ("classroom lights not working", "FACILITIES"),
            ("unauthorized access detected suspicious account", "SECURITY"),
            ("security camera offline in corridor", "SECURITY"),
            ("general issue needs support", "OTHER"),
        ]
        X = [x for x, _ in samples]
        y = [y for _, y in samples]
        pipe = Pipeline(
            [
                ("tfidf", TfidfVectorizer(ngram_range=(1, 2))),
                ("clf", LogisticRegression(max_iter=200)),
            ]
        )
        pipe.fit(X, y)
        return pipe

    def _train_priority_model(self):
        samples = [
            ("minor inconvenience intermittent issue", "LOW"),
            ("can wait until tomorrow", "LOW"),
            ("students affected but workaround exists", "MEDIUM"),
            ("performance degraded in one lab", "MEDIUM"),
            ("main service unstable frequent downtime", "HIGH"),
            ("many users cannot access portal", "HIGH"),
            ("server down during exam urgent immediate", "CRITICAL"),
            ("security breach data leak happening now", "CRITICAL"),
            ("fire alarm and power outage", "CRITICAL"),
        ]
        X = [x for x, _ in samples]
        y = [y for _, y in samples]
        pipe = Pipeline(
            [
                ("tfidf", TfidfVectorizer(ngram_range=(1, 2))),
                ("clf", LogisticRegression(max_iter=200)),
            ]
        )
        pipe.fit(X, y)
        return pipe

    @staticmethod
    def summarize(text: str, max_words: int = 18) -> str:
        words = text.split()
        if len(words) <= max_words:
            return text
        return " ".join(words[:max_words]) + "..."

    @staticmethod
    def resolution_template(category: str, priority: str) -> str:
        mapping = {
            "NETWORK": "Check core network health, restart affected access points, and verify routing/DNS.",
            "HARDWARE": "Inspect physical components, swap failed parts, and run diagnostics.",
            "SOFTWARE": "Check logs, rollback recent changes, and redeploy stable build if needed.",
            "FACILITIES": "Dispatch facilities team, isolate unsafe area, and complete repair checklist.",
            "SECURITY": "Escalate to security lead, isolate affected systems, and start incident response.",
            "OTHER": "Triage with support desk, gather more details, and route to the right team.",
        }
        base = mapping.get(category, mapping["OTHER"])
        if priority == "CRITICAL":
            return "Immediate escalation required. " + base
        return base

    def predict(self, title: str, description: str):
        text = f"{title} {description}".lower()
        category = self.category_model.predict([text])[0]
        priority = self.priority_model.predict([text])[0]

        cat_probs = self.category_model.predict_proba([text])[0]
        pri_probs = self.priority_model.predict_proba([text])[0]
        confidence = float((np.max(cat_probs) + np.max(pri_probs)) / 2.0)

        summary = self.summarize(description)
        resolution = self.resolution_template(category, priority)
        return AIResult(
            category=category,
            priority=priority,
            confidence=f"{confidence:.2f}",
            summary=summary,
            suggested_resolution=resolution,
        )


class OptionalLLM:
    def __init__(self):
        self.api_key = os.getenv("OPENAI_API_KEY", "").strip()
        self.model = os.getenv("OPENAI_MODEL", "gpt-4o-mini")
        self.client = None
        if self.api_key:
            try:
                from openai import OpenAI

                self.client = OpenAI(api_key=self.api_key)
            except Exception:
                self.client = None

    def generate_resolution(self, title: str, description: str, category: str, priority: str) -> Optional[str]:
        if not self.client:
            return None
        prompt = (
            "You are an IT operations assistant. Provide concise resolution steps for this issue. "
            "Return 2-3 actionable sentences."
            f"\nTitle: {title}\nDescription: {description}\nCategory: {category}\nPriority: {priority}"
        )
        try:
            resp = self.client.responses.create(
                model=self.model,
                input=prompt,
                temperature=0.2,
                max_output_tokens=180,
            )
            return resp.output_text.strip() if resp.output_text else None
        except Exception:
            return None

    def parse_chat_to_request(self, message: str) -> Optional[dict]:
        if not self.client:
            return None
        prompt = (
            "Convert user issue text into structured JSON with keys: title, description, "
            "category, priority, location. Use category from NETWORK/HARDWARE/SOFTWARE/FACILITIES/SECURITY/OTHER. "
            "Use priority from LOW/MEDIUM/HIGH/CRITICAL. If location missing, set 'Unknown'.\n"
            f"Issue: {message}"
        )
        try:
            resp = self.client.responses.create(
                model=self.model,
                input=prompt,
                temperature=0.1,
                max_output_tokens=220,
            )
            text = (resp.output_text or "").strip()
            if text.startswith("```"):
                text = text.strip("`")
            import json

            return json.loads(text)
        except Exception:
            return None
