extends Node
## Autoload `RpgEvents`: signal toàn cục (EventBus). Signal được thêm theo từng phase (M04).
##
## Phase 0: còn rỗng. Được `RpgRegistration.ensure_registered()` đăng ký để kiểm chứng
## việc tự đăng ký autoload (ADR-16, P0-03).
