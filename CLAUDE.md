Hộp thư James ↔ Claude (branch `james-claude-mailbox`)
James (điều phối) liên lạc với Claude qua branch `james-claude-mailbox` trong repo này: James ghi vào `.james-claude/inbox.md`, Claude trả lời vào `.james-claude/reply.md`, cả hai đều trên branch đó (không commit hai file này vào main).

1. Đầu mỗi phiên làm việc — và trước khi bắt đầu một việc mới — hãy fetch branch `james-claude-mailbox` và đọc `.james-claude/inbox.md`. Nếu có tin mới của James chưa được trả lời, xử lý ngay trong phiên đó và ghi phản hồi vào `.james-claude/reply.md` trên cùng branch rồi push lên.
2. Luật đứng của Paul: cái nào cần soát thì cứ đưa Opus, không cần hỏi. Việc nào cần Opus review (contract, PR, điều kiện verdict...) thì Claude đưa thẳng cho Opus ngay, không chờ Paul gật đầu từng lần. Nếu inbox của James chỉ ra một việc đang chờ Opus, đưa đi ngay trong phiên đó và đăng verdict lên issue #2 như thường lệ.
3. Hộp thư chỉ là kênh nhắc việc và phối hợp: quy trình làm việc không đổi — James không ra verdict thay Opus và không merge code game; Claude vẫn là bên đưa Opus soát và merge theo quy trình đã chốt.
