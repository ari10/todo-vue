<template>
  <h1>Todo List (Component)</h1>

  <input v-model="newTodo" placeholder="Tulis todo..." />
  <button @click="addTodo">Tambah</button>

  <ol>
    <TodoItem
      v-for="(todo, index) in todos"
      :key="index"
      :todo="todo"
      @remove="removeTodo(index)"
    />
  </ol>

  <p>Total todo: {{ todos.length }}</p>
</template>

<script setup>
import { ref } from 'vue'
import TodoItem from './components/TodoItem.vue'

const newTodo = ref('')
const todos = ref([])

function addTodo() {
  if (newTodo.value.trim() === '') return
  todos.value.push(newTodo.value)
  newTodo.value = ''
}

function removeTodo(index) {
  todos.value.splice(index, 1)
}
</script>
