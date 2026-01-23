<template>
  <div class="app">
    <div class="card">
      <h1>TODO LIST HARI INI</h1>

      <div class="input-group">
        <input v-model="newTodo" placeholder="Tulis todo..." />
        <button @click="addTodo">Tambah</button>
      </div>

      <ol class="todo-list">
        <TodoItem
          v-for="(todo, index) in todos"
          :key="index"
          :todo="todo"
          :index="index"
          @remove="removeTodo(index)"
          @toggle="toggleTodo(index)"
        />
      </ol>

      <div class="summary">
        <p>Total todo: <strong>{{ totalTodo }}</strong></p>
        <p>Todo selesai: <strong>{{ totalDone }}</strong></p>
      <p><button @click="fetchTodos" :disabled="loading">
  {{ loading ? 'Loading...' : '🔄 Refresh' }}
</button></p>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref,watch,computed,onMounted } from 'vue'
import TodoItem from './components/TodoItem.vue'

const newTodo = ref('')
const todos = ref([])
const loading = ref(false)
const error = ref(null)

const totalTodo = computed(() => todos.value.length)
const totalDone = computed(() =>
  todos.value.filter(todo => todo.done).length
)
function addTodo() {
  if (newTodo.value.trim() === '') return

  todos.value.push({
    text: newTodo.value,
    done: false
  })

  newTodo.value = ''
}
function toggleTodo(index) {
  todos.value[index].done = !todos.value[index].done
}
function removeTodo(index) {
  todos.value.splice(index, 1)
}
watch(
  todos,
  (newValue, oldValue) => {
    console.log('Todo berubah:', newValue)
  },
  { deep: true }
)
async function fetchTodos() {
  loading.value = true
  error.value = null

  try {
    const res = await fetch('https://jsonplaceholder.typicode.com/todos?_limit=5')
    const data = await res.json()

    todos.value = data.map(todo => ({
      text: todo.title,
      done: todo.completed
    }))
  } catch (err) {
    error.value = 'Gagal mengambil data'
  } finally {
    loading.value = false
  }
}
onMounted(() => {
  fetchTodos()
})
</script>
<style scoped>
.app {
  min-height: 100vh;
  display: flex;
  justify-content: center;
  align-items: center;
  background: #1e1e1e;
  color: #f5f5f5;
  font-family: Inter, system-ui, sans-serif;
}

.card {
  width: 420px;
  background: #2a2a2a;
  padding: 24px;
  border-radius: 14px;
  box-shadow: 0 20px 40px rgba(0,0,0,0.4);
}

h1 {
  text-align: center;
  margin-bottom: 20px;
  letter-spacing: 1px;
}

.input-group {
  display: flex;
  gap: 10px;
  margin-bottom: 20px;
}

input {
  flex: 1;
  padding: 10px 12px;
  border-radius: 8px;
  border: none;
  outline: none;
  background: #3a3a3a;
  color: #fff;
}

input::placeholder {
  color: #aaa;
}

button {
  padding: 10px 14px;
  border-radius: 8px;
  border: none;
  background: #4f46e5;
  color: white;
  cursor: pointer;
  font-weight: 600;
}

button:hover {
  background: #4338ca;
}

.todo-list {
  padding-left: 18px;
  margin-bottom: 16px;
}
.input-group {
  display: flex;
  gap: 8px;
  margin-bottom: 16px;
}

.summary {
  border-top: 1px solid #444;
  padding-top: 12px;
  font-size: 14px;
  opacity: 0.9;
}
.app {
  min-height: 100vh;
  display: flex;
  justify-content: center;
  align-items: center;
  background: #1e1e1e;
  color: #f5f5f5;
  padding: 16px; /* PENTING untuk HP */
}

.card {
  width: 100%;
  max-width: 420px; /* desktop */
  background: #2a2a2a;
  padding: 20px;
  border-radius: 14px;
  box-shadow: 0 20px 40px rgba(0,0,0,0.4);
}

h1 {
  text-align: center;
  font-size: 1.4rem;
  margin-bottom: 16px;
}
@media (max-width: 480px) {
  .input-group {
    flex-direction: column;
  }

  button {
    width: 100%;
  }
}
.todo-list {
  padding-left: 16px;
  margin-bottom: 16px;
}

</style>
