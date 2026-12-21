"""The judge's environment on route sub: python3 -m unittest test_env (from this folder)."""
import unittest

import llm


class Env(unittest.TestCase):
    def test_nothing_of_the_launching_shell_gets_through(self):
        shell = {"HOME": "/h", "USER": "u", "PATH": "/odd", "CLAUDE_EFFORT": "medium", "CLAUDECODE": "1",
                 "MAX_THINKING_TOKENS": "1", "ANTHROPIC_API_KEY": "k"}
        self.assertEqual(llm.clean_env(shell), {"HOME": "/h", "USER": "u", **llm.ENV_SET})

    def test_settings_name_the_environment_and_effort(self):
        s = llm.settings("sub", "high", 64000)
        self.assertEqual(s["effort"], "high")
        self.assertEqual(s["environment"]["set"], llm.ENV_SET)


if __name__ == "__main__":
    unittest.main()
