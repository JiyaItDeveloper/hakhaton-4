# Contributing to Todo Chat Bot

Thank you for your interest in contributing to the Todo Chat Bot project! This document provides guidelines and instructions for contributing.

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [Development Workflow](#development-workflow)
- [Coding Standards](#coding-standards)
- [Commit Guidelines](#commit-guidelines)
- [Pull Request Process](#pull-request-process)
- [Testing](#testing)
- [Documentation](#documentation)

## Code of Conduct

### Our Pledge

We are committed to providing a welcoming and inclusive environment for all contributors, regardless of background or identity.

### Expected Behavior

- Be respectful and considerate
- Use welcoming and inclusive language
- Accept constructive criticism gracefully
- Focus on what is best for the community
- Show empathy towards other community members

### Unacceptable Behavior

- Harassment, discrimination, or offensive comments
- Trolling or insulting/derogatory comments
- Public or private harassment
- Publishing others' private information without permission
- Other conduct which could reasonably be considered inappropriate

## Getting Started

### Prerequisites

Before contributing, ensure you have:

- Git installed
- Docker and Docker Compose
- Minikube (for Kubernetes development)
- Helm 3
- Python 3.10+
- Node.js 18+
- A code editor (VS Code recommended)

### Setting Up Development Environment

1. **Fork the repository**
   ```bash
   # Click "Fork" on GitHub, then clone your fork
   git clone https://github.com/YOUR_USERNAME/todo-chat-bot.git
   cd todo-chat-bot
   ```

2. **Add upstream remote**
   ```bash
   git remote add upstream https://github.com/ORIGINAL_OWNER/todo-chat-bot.git
   ```

3. **Install dependencies**
   ```bash
   # Backend
   cd ../Hackaton2-phase2
   python -m venv venv
   source venv/bin/activate  # or venv\Scripts\activate on Windows
   pip install -r requirements.txt

   # Frontend
   cd frontend
   npm install
   ```

4. **Set up environment variables**
   ```bash
   # Backend
   cp .env.example .env
   # Edit .env with your local configuration

   # Frontend
   cd frontend
   cp .env.example .env.local
   # Edit .env.local with your local configuration
   ```

5. **Start local development**
   ```bash
   # Start database
   docker run -d --name postgres-dev \
     -e POSTGRES_DB=todo_app \
     -e POSTGRES_USER=user \
     -e POSTGRES_PASSWORD=password \
     -p 5432:5432 \
     postgres:15

   # Start backend (in one terminal)
   cd ../Hackaton2-phase2
   uvicorn backend.main:app --reload --host 0.0.0.0 --port 7860

   # Start frontend (in another terminal)
   cd ../Hackaton2-phase2/frontend
   npm run dev
   ```

## Development Workflow

### 1. Create a Feature Branch

```bash
# Update your local main branch
git checkout main
git pull upstream main

# Create a new feature branch
git checkout -b feature/your-feature-name
```

### 2. Make Your Changes

- Write clean, readable code
- Follow the coding standards (see below)
- Add tests for new features
- Update documentation as needed
- Keep commits focused and atomic

### 3. Test Your Changes

```bash
# Run backend tests
cd ../Hackaton2-phase2
pytest

# Run frontend tests
cd frontend
npm test

# Test Kubernetes deployment
make deploy
```

### 4. Commit Your Changes

```bash
git add .
git commit -m "feat: add new feature"
```

### 5. Push and Create Pull Request

```bash
git push origin feature/your-feature-name
# Then create a PR on GitHub
```

## Coding Standards

### Python (Backend)

- Follow PEP 8 style guide
- Use type hints for function parameters and return values
- Maximum line length: 88 characters (Black formatter)
- Use meaningful variable and function names
- Write docstrings for all public functions and classes

**Example:**
```python
from typing import List, Optional
from sqlmodel import Session

def get_user_todos(
    session: Session,
    user_id: str,
    completed: Optional[bool] = None
) -> List[Todo]:
    """
    Retrieve todos for a specific user.

    Args:
        session: Database session
        user_id: User's unique identifier
        completed: Filter by completion status (optional)

    Returns:
        List of Todo objects
    """
    query = select(Todo).where(Todo.user_id == user_id)
    if completed is not None:
        query = query.where(Todo.completed == completed)
    return session.exec(query).all()
```

### TypeScript/React (Frontend)

- Use TypeScript for all new code
- Follow Airbnb React/JSX Style Guide
- Use functional components with hooks
- Use meaningful component and variable names
- Export types and interfaces

**Example:**
```typescript
interface TodoItemProps {
  todo: Todo;
  onToggle: (id: string) => void;
  onDelete: (id: string) => void;
}

export const TodoItem: React.FC<TodoItemProps> = ({
  todo,
  onToggle,
  onDelete,
}) => {
  return (
    <div className="todo-item">
      <input
        type="checkbox"
        checked={todo.completed}
        onChange={() => onToggle(todo.id)}
      />
      <span className={todo.completed ? 'completed' : ''}>
        {todo.description}
      </span>
      <button onClick={() => onDelete(todo.id)}>Delete</button>
    </div>
  );
};
```

### General Guidelines

- **DRY (Don't Repeat Yourself)**: Avoid code duplication
- **KISS (Keep It Simple, Stupid)**: Prefer simple solutions
- **YAGNI (You Aren't Gonna Need It)**: Don't add unnecessary features
- **Single Responsibility**: Each function/class should do one thing well
- **Comments**: Explain "why", not "what"

## Commit Guidelines

We follow the [Conventional Commits](https://www.conventionalcommits.org/) specification.

### Commit Message Format

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types

- **feat**: A new feature
- **fix**: A bug fix
- **docs**: Documentation changes
- **style**: Code style changes (formatting, missing semicolons, etc.)
- **refactor**: Code refactoring without changing functionality
- **test**: Adding or updating tests
- **chore**: Maintenance tasks (dependencies, build config, etc.)
- **perf**: Performance improvements
- **ci**: CI/CD changes

### Examples

```bash
# Feature
git commit -m "feat(auth): add password reset functionality"

# Bug fix
git commit -m "fix(api): resolve CORS issue for production domain"

# Documentation
git commit -m "docs(readme): update deployment instructions"

# Refactoring
git commit -m "refactor(todos): extract todo service logic"

# With body and footer
git commit -m "feat(k8s): add horizontal pod autoscaling

Add HPA configuration for backend and frontend deployments
to automatically scale based on CPU usage.

Closes #123"
```

## Pull Request Process

### Before Submitting

1. **Update your branch**
   ```bash
   git checkout main
   git pull upstream main
   git checkout feature/your-feature
   git rebase main
   ```

2. **Run all tests**
   ```bash
   make test
   ```

3. **Lint your code**
   ```bash
   make lint
   ```

4. **Update documentation**
   - Update README if needed
   - Add/update docstrings
   - Update API documentation

### PR Title and Description

- Use a clear, descriptive title
- Follow commit message format for title
- Provide detailed description of changes
- Reference related issues
- Include screenshots for UI changes
- List breaking changes (if any)

**Example PR Description:**
```markdown
## Description
Add password reset functionality to allow users to recover their accounts.

## Changes
- Add password reset endpoint to backend API
- Create password reset form in frontend
- Add email service for sending reset links
- Update user model with reset token fields

## Testing
- [ ] Unit tests added
- [ ] Integration tests added
- [ ] Manual testing completed
- [ ] Tested in Kubernetes environment

## Screenshots
[Add screenshots if applicable]

## Related Issues
Closes #123

## Breaking Changes
None
```

### Review Process

1. At least one maintainer must approve
2. All CI checks must pass
3. No merge conflicts
4. Code follows style guidelines
5. Tests are passing
6. Documentation is updated

### After Approval

- Maintainers will merge your PR
- Your branch will be deleted
- Changes will be included in next release

## Testing

### Backend Tests

```bash
# Run all tests
cd ../Hackaton2-phase2
pytest

# Run with coverage
pytest --cov=backend --cov-report=html

# Run specific test file
pytest tests/test_auth.py

# Run specific test
pytest tests/test_auth.py::test_user_registration
```

### Frontend Tests

```bash
# Run all tests
cd ../Hackaton2-phase2/frontend
npm test

# Run with coverage
npm test -- --coverage

# Run in watch mode
npm test -- --watch
```

### Integration Tests

```bash
# Deploy to Minikube
make deploy

# Run integration tests
# (Add your integration test commands here)
```

### Writing Tests

- Write tests for all new features
- Maintain or improve code coverage
- Test edge cases and error conditions
- Use descriptive test names
- Follow AAA pattern (Arrange, Act, Assert)

**Example Backend Test:**
```python
def test_create_todo_success(client, auth_headers):
    """Test successful todo creation."""
    # Arrange
    todo_data = {
        "description": "Test todo",
        "completed": False
    }

    # Act
    response = client.post(
        "/api/tasks",
        json=todo_data,
        headers=auth_headers
    )

    # Assert
    assert response.status_code == 200
    data = response.json()
    assert data["description"] == "Test todo"
    assert data["completed"] is False
```

**Example Frontend Test:**
```typescript
describe('TodoItem', () => {
  it('should toggle todo completion', () => {
    // Arrange
    const todo = { id: '1', description: 'Test', completed: false };
    const onToggle = jest.fn();

    // Act
    render(<TodoItem todo={todo} onToggle={onToggle} onDelete={jest.fn()} />);
    fireEvent.click(screen.getByRole('checkbox'));

    // Assert
    expect(onToggle).toHaveBeenCalledWith('1');
  });
});
```

## Documentation

### Code Documentation

- Add docstrings to all public functions and classes
- Use type hints in Python
- Use JSDoc comments in TypeScript
- Explain complex algorithms
- Document API endpoints

### Project Documentation

When making changes, update:

- **README.md**: For user-facing changes
- **specs/**: For feature specifications
- **API documentation**: For API changes
- **CHANGELOG.md**: For all changes

### Documentation Style

- Use clear, concise language
- Provide examples
- Include code snippets
- Add diagrams for complex concepts
- Keep documentation up-to-date

## Questions or Issues?

- **Questions**: Open a GitHub Discussion
- **Bugs**: Open a GitHub Issue with bug template
- **Features**: Open a GitHub Issue with feature template
- **Security**: Email security@example.com (do not open public issue)

## Recognition

Contributors will be recognized in:
- README.md contributors section
- Release notes
- Project documentation

Thank you for contributing to Todo Chat Bot! 🎉
