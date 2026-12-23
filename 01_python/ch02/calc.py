"""계산기 모듈"""

__all__ = ["add", "sub"]

print("__name__ :", __name__)
print("__file__:", __file__)
# print("__path__:", __path__)

NAME = "계산기"

def add(a, b):
    return a + b

def sub(a, b):
    return a - b
